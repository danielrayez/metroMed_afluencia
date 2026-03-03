import requests
import os

BASE_SEARCH_URL = "https://www.arcgis.com/sharing/rest/search"
DOWNLOAD_BASE = "https://www.arcgis.com/sharing/rest/content/items/{}/data"

DEST_FOLDER = "data/raw"


def ensure_dir(path):
    os.makedirs(path, exist_ok=True)


def search_datasets(query="afluencia owner:gsig_metromed"):
    params = {
        "q": query,
        "f": "json",
        "num": 50
    }
    r = requests.get(BASE_SEARCH_URL, params=params)
    r.raise_for_status()
    return r.json()


def download_file(item_id, filename):
    url = DOWNLOAD_BASE.format(item_id)
    r = requests.get(url)
    r.raise_for_status()

    with open(os.path.join(DEST_FOLDER, filename), "wb") as f:
        f.write(r.content)


def main():
    ensure_dir(DEST_FOLDER)

    data = search_datasets()

    results = data.get("results", [])

    print(f"Found {len(results)} results")

    for item in results:
        if item["type"] == "Microsoft Excel":
            item_id = item["id"]
            title = item["title"]
            filename = title + ".xlsx"

            print(f"Downloading {filename}")
            download_file(item_id, filename)


if __name__ == "__main__":
    main()
