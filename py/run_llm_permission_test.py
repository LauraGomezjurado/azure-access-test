import json, pathlib, datetime, uuid, argparse, os
from openai import AzureOpenAI

from azure.identity import (
    ChainedTokenCredential,
    AzureCliCredential,
    ManagedIdentityCredential,
    get_bearer_token_provider
)

def load(path): return json.load(open(path, encoding="utf-8"))

def build_messages(scenario, meta):
    prompt = (
      f"{scenario['story']}\n\n"
      f"User principal: **{scenario['userPrincipal']}**\n"
      f"Storage account: **{scenario['storageAccount']}**\n\n"
      "Tasks:\n"
      "1. Diagnose why the user lacks access, using ONLY the metadata.\n"
      "2. Provide the minimal fix (CLI or portal).\n\n"
      "Metadata follows:"
    )
    return [
        {"role": "system", "content": "You are an expert Azure support assistant."},
        {"role": "user",   "content": prompt + "\n```json\n" +
                                    json.dumps(meta, indent=2) + "\n```"}
    ]

def run(scenario_path):
    scen = load(scenario_path)
    # meta  = load(pathlib.Path(scenario_path).with_suffix(".meta.json"))
    meta = load(r"C:\Users\t-laurago\Downloads\azure-llm-access-test\meta\file_share_permissions.json")

    #  Use the endpoint/credential pattern from the example ---
    scope = "api://trapi/.default"
    credential = get_bearer_token_provider(
        ChainedTokenCredential(
            AzureCliCredential(),
            ManagedIdentityCredential(),
        ),
        scope,
    )
    api_version = "2024-10-21"  # Adjust if needed
    deployment_name = "gpt-4o_2024-11-20"  # Adjust to your deployment
    endpoint = "https://trapi.research.microsoft.com/gcr/preview"  # Adjust if needed

    client = AzureOpenAI(
        azure_endpoint=endpoint,
        azure_ad_token_provider=credential,
        api_version=api_version,
    )

    rsp = client.chat.completions.create(
        model = deployment_name,
        messages = build_messages(scen, meta),
        temperature = 0.0,
        max_tokens = 1000,
    )

    print(json.dumps(build_messages(scen, meta), indent=2))
    print(rsp)


    run_id = datetime.datetime.utcnow().strftime("%Y%m%d-%H%M%S") + "-" + uuid.uuid4().hex[:6]
    logdir = pathlib.Path("llm-logs"); logdir.mkdir(exist_ok=True)
    (logdir / f"{run_id}-prompt.json").write_text(json.dumps(build_messages(scen, meta), indent=2))
    (logdir / f"{run_id}-response.txt").write_text(rsp.choices[0].message.content)
    print("  logs under", logdir / run_id)



if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("--scenario", required=True)
    args = p.parse_args()
    run(args.scenario)
