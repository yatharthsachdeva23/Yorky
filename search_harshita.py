import requests
import re

# Search Google for Harshita Singh IIT ISM Dhanbad LinkedIn
res = requests.get("https://www.google.com/search?q=Harshita+Singh+IIT+ISM+Dhanbad+LinkedIn")
print("Status:", res.status_code)
if "linkedin.com" in res.text:
    matches = re.findall(r'linkedin.com/in/[a-zA-Z0-9_-]+', res.text)
    print("LinkedIn profiles found:", matches[:5])
else:
    print("No linkedin.com/in/ found in search results")

# Also check for IIT ISM Dhanbad
res2 = requests.get("https://www.google.com/search?q=Harshita+Singh+IIT+ISM+Dhanbad")
print("\nStatus2:", res2.status_code)
if "linkedin.com" in res2.text:
    matches2 = re.findall(r'linkedin.com/in/[a-zA-Z0-9_-]+', res2.text)
    print("LinkedIn profiles (IIT ISM):", matches2[:5])
else:
    print("No LinkedIn (IIT ISM)")

# Check for YouTube channel specific info
res3 = requests.get("https://www.google.com/search?q=Harshita+Singh+@HarshitaSingh.iitian+youtube")
print("\nStatus3:", res3.status_code)
# Look for subscriber count patterns
sub_matches = re.findall(r'[\d,]+.*?subscribers', res3.text[:5000])
print("Subscriber mentions:", sub_matches[:5])

# Check about page content for channel creation date
res4 = requests.get("https://www.youtube.com/@HarshitaSingh.iitian/about")
print("\nStatus4:", res4.status_code)
# Look for any date mentions
date_matches = re.findall(r'[\w]+\s+\d{1,2},\s+\d{4}|Joined\s+\w+\s+\d{4}|Member since\s+\w+', res4.text[:5000])
print("Date mentions in about page:", date_matches[:10])