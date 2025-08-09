import re
import yaml
import argparse
from pathlib import Path

def load_rules(profile):
    with open(f"configs/security/{profile}.json") as f:
        return yaml.safe_load(f)

def redact_content(content, rules):
    for rule in rules.get("redaction_rules", []):
        content = re.sub(rule["pattern"], rule["replacement"], content, flags=re.IGNORECASE)
    return content

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--input", required=True)
    parser.add_argument("--profile", default="standard")
    args = parser.parse_args()
    
    rules = load_rules(args.profile)
    with open(args.input, "r") as f:
        content = f.read()
    
    redacted = redact_content(content, rules)
    with open(args.input, "w") as f:
        f.write(redacted)

if __name__ == "__main__":
    main()