cat $ZAP_REPORT_FILENAME

if [ -e $ZAP_REPORT_FILENAME ]; then
    HIGH_RISK_COUNT=$(awk -F '</div>' '/<td class="risk-3">/{gsub(/<\/?[^>]+(>|$)/, "", $2); print $2}' $ZAP_REPORT_FILENAME)

    echo "High Risk Alerts Count: $HIGH_RISK_COUNT"

    awk -F '<div>' '/<td class="risk-3">/{gsub(/<\/div>/, "", $2); print $2}' $ZAP_REPORT_FILENAME

    if [ -n "$HIGH_RISK_COUNT" ] && [ $HIGH_RISK_COUNT -gt 0 ]; then
        echo "High risk vulnerabilities found."
        exit 1
    else
        echo "No high risk vulnerabilities found."
    fi
else
    echo "ZAP report not found"
    exit 1
fi
