
A
pytools/__init__.py*
ÿÛ÷Ø 4bec0e26a2b9c9f70bf952c102ea1b73
â
pytools/data_tools.pyœimport re
import pandas as pd
import np as np

class DDL:
    
    name = "Data Definition Language"
    
    def __init__(self, table, priority)
        self.table = table
        self.priority = priority
        
    def show_priority(self):
        return "table".{self.table}" has priority level".{self.priority}
        
ddl_providers = DDL("Providers",1)
ddl_orders = DDL("Orders",1)
ddl_customers = DDL("Customers",1)
        
if __name__ == "__main__":
    print("Testing DDL class construction", ddl_customers.show_priority())
    *
ÿÛ÷Ø ef640a1d823d800f06216989e8a2ff42
³
	README.mdù# Telco-360
This project will involve an all-encompassing telecom b2b operation with imitation data from fictional companies.

Competitor Analysis:
	-Pricing -> Project Pipeline
	-Inventory Management
	-Customer Retention
	
Internal Analysis:
	-Service Delivery Efficiency
	-Customer Conversion -> On Net
	-Geographic Expansion Opportunities

Stack:
	-Python
	-Snowflake
	-dbt
*
ÿÛ÷Ø 3855f77d7cbf8ff2ebaa164a69d14b68