import pandas as pd
import glob
import os

RAW_PATH = "../data/raw/*.xlsx"
MID_PATH = "../data/mid/mid_data.csv"

def clean_file(path):
    df = pd.read_excel(path, header=None)

    # encontrar donde empieza la tabla real
    mask = df.apply(
        lambda row: row.astype(str).str.contains("Día|Dia", case=False, regex=True).any(),
        axis=1
    )
    start_index = mask.idxmax()

    # cortar desde ahí
    df = df.iloc[start_index:].reset_index(drop=True)

    # usar fila 1 como header real (horas)
    df.columns = df.iloc[1]
    df = df.iloc[2:].reset_index(drop=True)

    # renombrar primeras columnas
    df.columns.values[0] = "dia"
    df.columns.values[1] = "linea_servicio"

    # eliminar headers repetidos
    df = df[df["dia"] != "Día"]
    df = df[df["dia"] != "Dia"]

    df["source"] = os.path.basename(path)

    return df


def main():
    files = glob.glob(RAW_PATH)
    dfs = [clean_file(f) for f in files]
    df_all = pd.concat(dfs, ignore_index=True)

    # asegurar carpeta interim
    os.makedirs("../data/mid", exist_ok=True)

    # guardar resultado limpio estructural
    df_all.to_csv(MID_PATH, index=False)

    print("Archivo guardado en data/mid/")
    print("Total filas:", len(df_all))

if __name__ == "__main__":
    df_final = main()