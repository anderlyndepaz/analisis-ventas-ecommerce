"""Limpia "Online Retail.xlsx" (UCI) y genera una tabla CSV por entidad en salida/."""
import sys
from pathlib import Path
import pandas as pd

ENTRADA = Path(sys.argv[1] if len(sys.argv) > 1 else "Online Retail.xlsx")
SALIDA = Path("salida")
SALIDA.mkdir(exist_ok=True)

leer = pd.read_csv if ENTRADA.suffix == ".csv" else pd.read_excel
df = leer(ENTRADA, dtype={"InvoiceNo": str, "StockCode": str})
informe = [("Filas originales", len(df))]


def quitar(motivo, mascara):
    """Descarta filas y deja constancia de cuántas y por qué."""
    global df
    informe.append((motivo, -int(mascara.sum())))
    df = df[~mascara]


df["StockCode"] = df["StockCode"].str.strip().str.upper()
df["InvoiceNo"] = df["InvoiceNo"].str.strip().str.upper()
df["InvoiceDate"] = pd.to_datetime(df["InvoiceDate"])

quitar("Duplicados exactos", df.duplicated())
# Portes, ajustes y comisiones no son productos: sus códigos no empiezan por 5 cifras
quitar("Códigos que no son productos", ~df["StockCode"].str.fullmatch(r"\d{5}[A-Z]{0,2}", na=False))
quitar("Precio cero o negativo", df["UnitPrice"] <= 0)
df["es_devolucion"] = df["InvoiceNo"].str.startswith("C")
quitar("Cantidad incoherente", (df["Quantity"] == 0) | ((df["Quantity"] < 0) != df["es_devolucion"]))
informe.append(("Filas finales", len(df)))
sin_cliente = int(df["CustomerID"].isna().sum())

df["CustomerID"] = df["CustomerID"].astype("Int64")
descripcion = (df.dropna(subset=["Description"]).assign(Description=lambda d: d["Description"].str.strip())
               .groupby("StockCode")["Description"].agg(lambda s: s.mode().iloc[0]))

tablas = {
    "clientes": pd.DataFrame({"cliente_id": sorted(df["CustomerID"].dropna().unique())}),
    "productos": pd.DataFrame({"producto_id": sorted(df["StockCode"].unique())})
        .assign(descripcion=lambda d: d["producto_id"].map(descripcion).fillna("Sin descripción")),
    "facturas": df.drop_duplicates("InvoiceNo")[["InvoiceNo", "CustomerID", "InvoiceDate", "Country", "es_devolucion"]]
        .set_axis(["factura_id", "cliente_id", "fecha", "pais", "es_devolucion"], axis=1),
    "lineas": df[["InvoiceNo", "StockCode", "Quantity", "UnitPrice"]]
        .set_axis(["factura_id", "producto_id", "cantidad", "precio"], axis=1),
}
for nombre, tabla in tablas.items():
    tabla.to_csv(SALIDA / f"{nombre}.csv", index=False)

texto = "\n".join(f"{motivo}: {n}" for motivo, n in informe) + f"\nFilas sin cliente (se conservan): {sin_cliente}\n"
(SALIDA / "calidad.txt").write_text(texto, encoding="utf-8")
print(texto)
