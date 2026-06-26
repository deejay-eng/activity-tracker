import httpx
import json
import argparse
from pathlib import Path

def main():
    parser = argparse.ArgumentParser(description="Upload test data to local API")
    parser.add_argument("file", type=str, help="Path to the generated JSON file")
    args = parser.parse_args()

    file_path = Path(args.file)
    if not file_path.exists():
        print(f"Error: {file_path} not found")
        return

    with open(file_path, "r") as f:
        data = json.load(f)

    # We need to send just the list of chunks to the batch endpoint
    chunks = data.get("chunks", [])
    
    print(f"Uploading {len(chunks)} chunks for scenario: {data.get('description')}...")

    # The payload expects: {"chunks": [...]}
    payload = {"chunks": chunks}

    try:
        response = httpx.post(
            "http://localhost:8000/api/v1/chunks/raw/batch",
            json=payload,
            timeout=30.0
        )
        print(f"Status: {response.status_code}")
        print("Response:", json.dumps(response.json(), indent=2))
        
        if response.status_code == 202:
            print("\nSuccess! The Celery workers are now analyzing this data in the background.")
            print(f"You can check the results by navigating to:")
            print(f"http://localhost:8000/api/v1/fraud/summary/{data['user_id']}?date={data['date']}")
    except Exception as e:
        print(f"Failed to connect to API: {e}")

if __name__ == "__main__":
    main()
