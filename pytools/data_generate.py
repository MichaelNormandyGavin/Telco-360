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
org_segment_weights = [0.05, 0.15, 0.80]
org_industries = ["Technology", "Healthcare", "Finance", "Retail", "Manufacturing", "Education", "Transportation", "Energy", "Entertainment", "Hospitality"]

for i in range(1000):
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
    state = dummy_data.state_abbr(include_territories=False)
    zip_code = dummy_data.postcode_in_state(state_abbr=state)

    org_table[i]["org_latitude"] = float(lat)
    org_table[i]["org_longitude"] = float(lon)
    org_table[i]["org_address"] = dummy_data.street_address()
    org_table[i]["org_city"] = city
    org_table[i]["org_state"] = state
    org_table[i]["org_zip"] = zip_code
    

def generate_org_data():
    org_df = pd.DataFrame(org_table)
    return org_df

def save_data_to_csv(org_df, file_path):
    org_df.to_csv(file_path, index=False,encoding='utf-8')

org_df = generate_org_data()

##mapping org_segment to location_count

segment_mapping = {
    "Enterprise": {i: 1/i for i in range(20, 501)},
    "Mid-Market": {i: 1/i for i in range(5, 25)},
    "Small Business": {1: 0.8, 2:.10, 3:.05, 4: .03, 5: 0.02}
}

##print(segment_mapping["Enterprise"])

org_df = org_df.assign(location_count=org_df['org_segment'].map(lambda x: random.choices(list(segment_mapping[x].keys()), weights=list(segment_mapping[x].values()))[0]))

for i in range(len(org_table)):
    org_table[i]["location_count"] = org_df.loc[i, "location_count"]

save_data_to_csv(org_df.iloc[:,:-1], OUTPUT_DIR /"org_data.csv")

## Generating Customer data

customer_table = []

def generate_customer_data():
    customer_df = pd.DataFrame(customer_table)
    return customer_df

def build_customer(org_id,cust_name,cust_contact,**kwargs):
    return{
        "org_id": org_id,
        "customer_id": f"CUST{len(customer_table):05d}",
        "customer_name": cust_name,
        "customer_contact": cust_contact,
        "customer_email": kwargs.get("cust_email"),
        "customer_phone": kwargs.get("cust_phone"),
        "customer_latitude": kwargs.get("cust_lat"),
        "customer_longitude": kwargs.get("cust_lon"),
        "customer_address": kwargs.get("cust_address"),
        "customer_city": kwargs.get("cust_city"),
        "customer_state": kwargs.get("cust_state"),
        "customer_zip": kwargs.get("cust_zip"),
        "customer_segment": kwargs.get("cust_segment"),
        "customer_industry": kwargs.get("cust_industry")
    }

for org in org_table:
    for i in range(org["location_count"]):

        domain = org["org_email"].split("@")[1]

        if i == 0:
            org_id = org["org_id"]
            cust_name = org["org_name"]
            cust_contact = org["org_contact"]
            cust_email = org["org_email"]
            cust_phone = org["org_phone"]
            cust_lat = org["org_latitude"]
            cust_lon = org["org_longitude"]
            cust_state = org["org_state"]
            cust_address = org["org_address"]
            cust_city = org["org_city"]
            cust_zip = org["org_zip"]
            cust_segment = org["org_segment"]
        else:
            org_id = org["org_id"]
            cust_contact = dummy_data.name()
            cust_email = email_local_part(cust_contact) + "@" + domain
            cust_phone = dummy_data.phone_number() 
            cust_lat, cust_lon, cust_city, _, _ = dummy_data.local_latlng(country_code="US")
            cust_state = dummy_data.state_abbr(include_territories=False)
            cust_zip = dummy_data.postcode_in_state(state_abbr=cust_state)
            cust_name = org["org_name"] +": " + cust_city
            cust_address = dummy_data.street_address()        
            cust_segment = org["org_segment"]

        
        customer_table.append(build_customer(
            org_id=org["org_id"],
            cust_name=cust_name,
            cust_contact=cust_contact,
            cust_email=cust_email,
            cust_phone=cust_phone,
            cust_lat=float(cust_lat),
            cust_lon=float(cust_lon),
            cust_address=cust_address,
            cust_city=cust_city,
            cust_state=cust_state,
            cust_zip=cust_zip,
            cust_segment=cust_segment,
            cust_industry=org["org_industry"]
        ))

cust_df = generate_customer_data()
print(org_df.value_counts("location_count"))

save_data_to_csv(cust_df, OUTPUT_DIR /"customer_data.csv")