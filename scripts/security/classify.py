import json
import argparse
from pathlib import Path

def classify_files(files, config_path):
    with open(config_path) as f:
        config = json.load(f)
    
    sensitive = []
    non_sensitive = []
    
    for file in files:
        file_str = str(file)
        if any(path in file_str for path in config['sensitive_paths']):
            sensitive.append(file_str)
        else:
            non_sensitive.append(file_str)
    
    return {
        "sensitive": sensitive,
        "non_sensitive": non_sensitive
    }

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--input", type=argparse.FileType('r'))
    parser.add_argument("--output", required=True)
    args = parser.parse_args()
    
    files = [line.strip() for line in args.input if line.strip()]
    result = classify_files(files, "configs/deployment/hybrid-config.yaml")
    
    with open(args.output, 'w') as f:
        json.dump(result, f, indent=2)

if __name__ == "__main__":
    main()