import sys
import re

ZAP_REPORT_FILENAME = "zap_report.html"

def check_vulnerabilities():
    print("Checking for vulnerabilities")
    try:
        with open(ZAP_REPORT_FILENAME, "r") as report_file:
            report_content = report_file.read()
            high_risk_count = extract_high_risk_count(report_content)
            print(f"High Risk Alerts Count: {high_risk_count}")

            if high_risk_count > 0:
                print("High risk vulnerabilities found.")
                sys.exit(1)
            else:
                print("No high risk vulnerabilities found.")
    except FileNotFoundError:
        print("ZAP report not found")
        sys.exit(1)

def extract_high_risk_count(report_content):
    match = re.search(r'<td class="risk-3">.*?<div>\s*(\d+)\s*</div>', report_content, re.DOTALL)
    if match:
        return int(match.group(1))
    else:
        return 0