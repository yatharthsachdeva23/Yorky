import os

def check_file(path, label):
    print(f"\n--- {label} ({path}) ---")
    if os.path.exists(path):
        lines = open(path, encoding="utf-8", errors="ignore").readlines()
        for i, l in enumerate(lines):
            if any(k in l.lower() for k in ["aman", "hub", "parent"]):
                print(f"L{i+1}: {ascii(l.strip())}")
    else:
        print("FILE NOT FOUND!")

check_file("competitor_intelligence/00_MASTER_COMPETITOR_RADAR.md", "WORKSPACE MASTER RADAR")
check_file("Yorky Vault/02 - Competitor Intelligence/00 - Master Competitor Radar.md", "VAULT MASTER RADAR")
check_file("Yorky Vault/02 - Competitor Intelligence/Direct Competitors/Aman Dhattarwal.md", "VAULT AMAN DHATTARWAL MD")
check_file("competitor_intelligence/direct_competitors/aman_dhattarwal/active_insights.md", "CANONICAL AMAN ACTIVE INSIGHTS")
