#!/bin/bash
# Script to fix markdown formatting issues in reports

# Fix the Production Readiness Report
echo "Fixing Production Readiness Report..."
sed -i '1 i\\' /Polyglot.fi/PRODUCTION_READINESS_REPORT_2025_09_21.md
sed -i '/^# Polyglot.fi Production Readiness Report/ a\\' /Polyglot.fi/PRODUCTION_READINESS_REPORT_2025_09_21.md
sed -i 's/^**September 21, 2025**$/## September 21, 2025/' /Polyglot.fi/PRODUCTION_READINESS_REPORT_2025_09_21.md
sed -i '/^## September 21, 2025/ a\\' /Polyglot.fi/PRODUCTION_READINESS_REPORT_2025_09_21.md

# Fix list formatting issues
sed -i 's/^#### /\n#### /g' /Polyglot.fi/PRODUCTION_READINESS_REPORT_2025_09_21.md
sed -i 's/^- /\n- /g' /Polyglot.fi/PRODUCTION_READINESS_REPORT_2025_09_21.md
sed -i 's/```html/\n```html/g' /Polyglot.fi/PRODUCTION_READINESS_REPORT_2025_09_21.md
sed -i 's/```javascript/\n```javascript/g' /Polyglot.fi/PRODUCTION_READINESS_REPORT_2025_09_21.md

# Fix MEGA_DEX_IMPLEMENTATION_PLAN if needed
echo "Checking MEGA_DEX_IMPLEMENTATION_PLAN..."
if [ -f /Polyglot.fi/MEGA_DEX_IMPLEMENTATION_PLAN_2025_09_21.md ]; then
  sed -i '1 i\\' /Polyglot.fi/MEGA_DEX_IMPLEMENTATION_PLAN_2025_09_21.md
  sed -i '/^# MEGA DEX IMPLEMENTATION PLAN/ a\\' /Polyglot.fi/MEGA_DEX_IMPLEMENTATION_PLAN_2025_09_21.md
  sed -i 's/^#### /\n#### /g' /Polyglot.fi/MEGA_DEX_IMPLEMENTATION_PLAN_2025_09_21.md
  sed -i 's/^- /\n- /g' /Polyglot.fi/MEGA_DEX_IMPLEMENTATION_PLAN_2025_09_21.md
fi

echo "Done! Markdown files are now properly formatted."
