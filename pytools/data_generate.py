from datetime import date, timedelta
from pathlib import Path
import numpy as np
import pandas as pd
from faker import Faker
##from geopy.geocoders import Nominatim
import random
import re

gen_seed = 1730
Faker.seed(gen_seed)
random.seed(gen_seed)

##geolocator = Nominatim(user_agent="org_data_generator")

dummy_data = Faker("en_US")

OUTPUT_DIR = Path("data/generated/")
OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

def email_local_part(name):
    return re.sub(r"[^a-z.]", "", name.replace(" ", ".").lower())

## Generating Organization data

org_table = []

org_segments = ["Enterprise", "Mid-Market", "Small Business"]
org_segment_weights = [0.15, 0.35, 0.50]
org_industries = ["Technology", "Healthcare", "Finance", "Retail", "Manufacturing", "Education", "Transportation", "Energy", "Entertainment", "Hospitality"]

for i in range(350):
    org_table.append({
        "org_id": f"ORG{i:05d}",
        "org_name": dummy_data.company(),
        "org_contact": dummy_data.name(),
        "org_phone": dummy_data.phone_number(),
        "org_segment": random.choices(org_segments, weights=org_segment_weights)[0],
        "org_industry": random.choice(org_industries)
    })

##email + address generation
for i in range(len(org_table)):
    org_table[i]["org_email"] = (
        email_local_part(org_table[i]["org_contact"]) + "@" 
        + email_local_part( org_table[i]["org_name"]) + "-example.com"
    )

    lat, lon, city, state, _ = dummy_data.local_latlng(country_code="US")
    state = dummy_data.state_abbr()
    zip_code = dummy_data.postcode_in_state(state_abbr=state)

    org_table[i]["org_latitude"] = float(lat)
    org_table[i]["org_longitude"] = float(lon)
    org_table[i]["org_city"] = city
    org_table[i]["org_state"] = state
    org_table[i]["org_zip"] = zip_code
    org_table[i]["org_address"] = dummy_data.street_address()

def generate_org_data():
    org_df = pd.DataFrame(org_table)
    return org_df

def save_org_data_to_csv(org_df, file_path):
    org_df.to_csv(file_path, index=False)

org_df = generate_org_data()
save_org_data_to_csv(org_df, OUTPUT_DIR /"org_data.csv")

## Generating Customer data