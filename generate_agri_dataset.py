# generate_agri_dataset.py
from __future__ import annotations
import os, math, random
from dataclasses import dataclass
from datetime import date, timedelta
import pandas as pd

SEED = 42
random.seed(SEED)

OUT_DIR = os.path.join("agri_dwh", "seeds")
os.makedirs(OUT_DIR, exist_ok=True)

# -------- Parameters (standard pro) --------
START = date(2024, 1, 1)
END   = date(2025, 12, 31)   # 2 years
N_FARMS = 200
N_CROPS = 12
REGIONS = [
    "Abidjan", "Yopougon", "Cocody", "Treichville",
    "Bouaké", "Korhogo", "Daloa", "San-Pédro",
    "Yamoussoukro", "Man", "Bondoukou", "Odienné",
    "Gagnoa", "Abengourou", "Divo", "Sinfra",
    "Séguéla", "Aboisso", "Dabou", "Grand-Bassam"
]

CROPS = [
    ("C001","Cacao"), ("C002","Café"), ("C003","Riz"), ("C004","Maïs"),
    ("C005","Manioc"), ("C006","Banane plantain"), ("C007","Anacarde"), ("C008","Hévéa"),
    ("C009","Igname"), ("C010","Tomate"), ("C011","Oignon"), ("C012","Piment")
]

# Per-crop baseline: typical tons per sale + base market price (FCFA/kg) in rough bands
CROP_PARAMS = {
    "C001": dict(mu_tons=1.2,  base_fcfa_per_kg=1400),
    "C002": dict(mu_tons=0.9,  base_fcfa_per_kg=1100),
    "C003": dict(mu_tons=2.8,  base_fcfa_per_kg=450),
    "C004": dict(mu_tons=2.2,  base_fcfa_per_kg=350),
    "C005": dict(mu_tons=3.0,  base_fcfa_per_kg=220),
    "C006": dict(mu_tons=2.0,  base_fcfa_per_kg=300),
    "C007": dict(mu_tons=1.8,  base_fcfa_per_kg=650),
    "C008": dict(mu_tons=1.5,  base_fcfa_per_kg=500),
    "C009": dict(mu_tons=2.6,  base_fcfa_per_kg=280),
    "C010": dict(mu_tons=1.4,  base_fcfa_per_kg=600),
    "C011": dict(mu_tons=1.0,  base_fcfa_per_kg=550),
    "C012": dict(mu_tons=0.8,  base_fcfa_per_kg=900),
}

def daterange(d0: date, d1: date):
    d = d0
    while d <= d1:
        yield d
        d += timedelta(days=1)

def season_factor(d: date) -> float:
    # simple annual sinus seasonality in [0.8, 1.2]
    doy = d.timetuple().tm_yday
    return 1.0 + 0.2 * math.sin(2 * math.pi * doy / 365.25)

def rain_mm(d: date, region: str) -> float:
    # region baseline + seasonality + noise
    # coastal regions slightly wetter
    coastal = region in {"Abidjan","Grand-Bassam","San-Pédro","Aboisso","Dabou","Treichville","Cocody","Yopougon"}
    base = 6.0 if coastal else 4.0
    val = base * season_factor(d) + random.gauss(0, 2.2)
    return max(0.0, round(val, 1))

def temp_c(d: date, region: str) -> float:
    coastal = region in {"Abidjan","Grand-Bassam","San-Pédro","Aboisso","Dabou","Treichville","Cocody","Yopougon"}
    base = 27.0 if coastal else 28.0
    # inverse relation with rain a bit
    t = base + 1.0 * math.cos(2*math.pi*d.timetuple().tm_yday/365.25) + random.gauss(0, 0.8)
    return round(t, 1)

# ---------- Dimensions ----------
farms = []
for i in range(1, N_FARMS+1):
    farm_id = f"F{i:04d}"
    region = random.choice(REGIONS)
    size_hectares = round(random.uniform(1.5, 45.0), 1)
    farms.append((farm_id, region, size_hectares))

df_farms = pd.DataFrame(farms, columns=["farm_id","region","size_hectares"])

df_crops = pd.DataFrame([(cid, cname) for cid, cname in CROPS], columns=["crop_id","crop_name"])

# ---------- Weather (daily per region) ----------
weather_rows = []
for d in daterange(START, END):
    for r in REGIONS:
        rm = rain_mm(d, r)
        tc = temp_c(d, r)
        weather_rows.append((d, r, rm, tc))
df_weather = pd.DataFrame(weather_rows, columns=["date","region","rainfall_mm","temperature_avg"])

# ---------- Market prices (daily per crop) ----------
market_rows = []
for d in daterange(START, END):
    sf = season_factor(d)
    for crop_id, _ in CROPS:
        base = CROP_PARAMS[crop_id]["base_fcfa_per_kg"]
        # price seasonality + noise
        p = base * (0.9 + 0.2*sf) + random.gauss(0, base*0.05)
        p = max(80, p)
        market_rows.append((crop_id, d, int(round(p))))
df_market = pd.DataFrame(market_rows, columns=["crop_id","date","market_price_fcfa_per_kg"])

# ---------- Sales (transactions) ----------
# realistic: not every farm sells every day; frequency depends on farm size
farm_to_region = dict(zip(df_farms["farm_id"], df_farms["region"]))
farm_to_size = dict(zip(df_farms["farm_id"], df_farms["size_hectares"]))

sales_rows = []
sale_id = 1

# pre-index market price for fast lookup
market_key = {(row.crop_id, row.date): row.market_price_fcfa_per_kg for row in df_market.itertuples(index=False)}
# pre-index rain by (date, region)
rain_key = {(row.date, row.region): row.rainfall_mm for row in df_weather.itertuples(index=False)}

for d in daterange(START, END):
    for farm_id in df_farms["farm_id"]:
        size = farm_to_size[farm_id]
        # probability of a sale on a given day (bigger farm, more likely)
        p_sale = min(0.35, 0.04 + size / 200.0)  # 0.04..0.35
        if random.random() > p_sale:
            continue

        # 1-3 sales lines possible that day
        n_lines = 1 if random.random() < 0.75 else (2 if random.random() < 0.85 else 3)
        region = farm_to_region[farm_id]
        rain = rain_key[(d, region)]
        for _ in range(n_lines):
            crop_id, _ = random.choice(CROPS)
            mu = CROP_PARAMS[crop_id]["mu_tons"]

            # yield impacted slightly by rain (more rain -> slightly higher quantity)
            rain_factor = 0.9 + min(0.3, rain / 50.0)  # ~0.9..1.2
            qty = random.lognormvariate(math.log(mu * rain_factor), 0.35)
            qty = round(max(0.1, qty), 2)

            price_kg = market_key[(crop_id, d)]
            # transaction price around market with spread
            tx_price_kg = max(50, int(round(price_kg * random.uniform(0.92, 1.08))))
            revenue = int(round(qty * 1000 * tx_price_kg))

            sales_rows.append((sale_id, farm_id, crop_id, qty, tx_price_kg, revenue, d))
            sale_id += 1

df_sales = pd.DataFrame(
    sales_rows,
    columns=["sale_id","farm_id","crop_id","quantity_tons","sale_price_fcfa_per_kg","revenue_fcfa","sale_date"]
)

# ---------- Inject controlled data quality issues (for dbt tests later) ----------
# 1) some NULL criticals
if len(df_sales) > 0:
    idx = df_sales.sample(frac=0.002, random_state=SEED).index
    df_sales.loc[idx, "farm_id"] = None

# 2) duplicate rows
dup_sample = df_sales.sample(frac=0.001, random_state=SEED+1)
df_sales = pd.concat([df_sales, dup_sample], ignore_index=True)

# 3) outliers (huge quantity)
out_idx = df_sales.sample(frac=0.001, random_state=SEED+2).index
df_sales.loc[out_idx, "quantity_tons"] = df_sales.loc[out_idx, "quantity_tons"] * 20

# ---------- Write seeds ----------
# Use current directory instead of "agri_dwh"
OUT_DIR = "seeds"
os.makedirs(OUT_DIR, exist_ok=True)

df_sales.to_csv(os.path.join(OUT_DIR, "sales.csv"), index=False)
df_weather.to_csv(os.path.join(OUT_DIR, "weather.csv"), index=False)
df_market.to_csv(os.path.join(OUT_DIR, "market_prices.csv"), index=False)
df_farms.to_csv(os.path.join(OUT_DIR, "farms.csv"), index=False)
df_crops.to_csv(os.path.join(OUT_DIR, "crops.csv"), index=False)

print("✅ Generated:")
print(f"- sales.csv rows: {len(df_sales):,}")
print(f"- weather.csv rows: {len(df_weather):,}")
print(f"- market_prices.csv rows: {len(df_market):,}")
print(f"- farms.csv rows: {len(df_farms):,}")
print(f"- crops.csv rows: {len(df_crops):,}")
