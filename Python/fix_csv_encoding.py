
import pandas as pd
import unicodedata

input_file = "data/raw/Kaggle_UTF8.csv"
output_file = "data/raw/Kaggle_MYSQL.csv"

df = pd.read_csv(
    input_file,
    encoding="utf-8-sig",
    encoding_errors="replace"
)

# Convert text to ASCII-compatible characters
for col in df.select_dtypes(include="object").columns:
    df[col] = df[col].map(
        lambda x: unicodedata.normalize("NFKD", x)
        .encode("ascii", "ignore")
        .decode("ascii")
        if isinstance(x, str) else x
    )

df.to_csv(
    output_file,
    index=False,
    encoding="ascii"
)

print("MySQL-compatible CSV created!")
print("Rows:", len(df))
print("Columns:", len(df.columns))
print("File:", output_file)
