#!/bin/sh

# Display the content of the report
echo "Checking for vulnerabilities"
cat $ZAP_REPORT_FILENAME

if [ -e $ZAP_REPORT_FILENAME ]; then
    echo "ZAP report found"
    awk -F '</div>' '/<td class="risk-3">/{gsub(/<\/div>/, "", $2); gsub(/[^0-9]/, "", $2); print $2}' $ZAP_REPORT_FILENAME > /tmp/high_risk_count
    echo "Raw Content:"
    cat /tmp/high_risk_count
    echo "High Risk Alerts Count: $(cat /tmp/high_risk_count)"
    cat /tmp/high_risk_count
    if [ -s /tmp/high_risk_count ]; then
        HIGH_RISK_COUNT=$(cat /tmp/high_risk_count)
        echo "Debug: Extracted High Risk Count: $HIGH_RISK_COUNT"
        if [ "$HIGH_RISK_COUNT" -gt 0 ]; then
            echo "High risk vulnerabilities found."
            exit 1
        else
            echo "No high risk vulnerabilities found."
        fi
    else
        echo "High risk count file is empty."
    fi
else
    echo "ZAP report not found"
    exit 1
fi