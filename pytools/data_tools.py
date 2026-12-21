import re
import pandas as pd
import numpy as np

class DDL:
    
    name = "Data Definition Language"
    
    def __init__(self, table, priority):
        self.table = table
        self.priority = priority
        
    def show_priority(self):
        return f"Table '{self.table}' has priority level {self.priority}"
        
ddl_providers = DDL("Providers",1)
ddl_orders = DDL("Orders",1)
ddl_customers = DDL("Customers",1)
        
if __name__ == "__main__":
    print("Testing DDL class construction", ddl_customers.show_priority())
    