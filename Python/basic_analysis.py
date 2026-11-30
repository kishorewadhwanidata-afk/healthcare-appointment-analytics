
import pandas as pd
from pathlib import Path

# Load cleaned data
project_folder = Path(__file__).resolve().parents[1]
file_path = project_folder / "data" / "raw" / "Processed" / "appointments_clean.csv"

df = pd.read_csv(file_path, dtype={"PatientId": "string"})

print("DATASET OVERVIEW")
print("Rows and columns:", df.shape)

print("\nMISSING VALUES")
print(df.isnull().sum().sum())

print("\nAPPOINTMENT STATUS")
print(df["No_show"].value_counts())

print("\nNO-SHOW RATE (%)")
print(round((df["No_show"].eq("Yes").mean()) * 100, 2))

print("\nAGE SUMMARY")
print(df["Age"].describe())

print("\nWAITING DAYS SUMMARY")
print(df["WaitingDays"].describe())
