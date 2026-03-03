import pandas as pd
import numpy as np
import os
import glob

MID_PATH = "../data/mid"
FINAL_PATH = "../data/final/final_data.csv"


def convert_fecha(x):
    if pd.isna(x):
        return np.nan

    # Intentar como número (serial Excel)
    try:
        x_num = float(x)
        if x_num > 20000:
            return pd.to_datetime(x_num, origin="1899-12-30", unit="D").date()
    except:
        pass

    # Intentar como texto con formato mixto
    return pd.to_datetime(x, dayfirst=True, format="mixed").date()


def main():
    files = glob.glob(os.path.join(MID_PATH, "*.csv"))

    dfs = []

    for file in files:
        df = pd.read_csv(file)

        # Eliminar últimas 2 columnas (total y source)
        df = df.iloc[:, :-2]

        # Unpivot horas
        df = df.melt(
            id_vars=["dia", "linea_servicio"],
            var_name="hora",
            value_name="pasajeros"
        )

        # Normalizar fecha
        df["dia"] = df["dia"].apply(convert_fecha)

        # Limpiar hora (quitar segundos)
        df["hora"] = df["hora"].astype(str).str[:-3]

        # Normalizar línea
        df["linea_servicio"] = df["linea_servicio"].str.upper()

        # Rellenar nulos en pasajeros
        df["pasajeros"] = df["pasajeros"].fillna(0).astype(int)

        dfs.append(df)

    df_final = pd.concat(dfs, ignore_index=True)

    # Crear carpeta final si no existe
    os.makedirs("../data/final", exist_ok=True)

    # Guardar resultado final
    df_final.to_csv(FINAL_PATH, index=False)

    print("Archivo final generado.")
    print("Total filas:", len(df_final))


if __name__ == "__main__":
    main()