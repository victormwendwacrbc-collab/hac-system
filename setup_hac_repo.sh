bash setup_hac_repo.sh
#!/bin/bash
set -e

# === CONFIGURATION ===
GITHUB_USER="your-username"       # <-- replace with your GitHub username
REPO_NAME="hac-system"            # <-- replace with your GitHub repo name
BRANCH="main"

# === PREP ===
echo "[*] Creating project folder..."
mkdir -p $REPO_NAME
cd $REPO_NAME

echo "[*] Initializing git..."
git init -b $BRANCH

# === BACKEND ===
mkdir -p backend/src backend/__tests__ backend/migrations
cat > backend/server.js <<'EOF'
const express = require("express");
const bodyParser = require("body-parser");
const app = express();
app.use(bodyParser.json());

// Import modules
const accounting = require("./src/accounting");
const crm = require("./src/crm_routes");
const hr = require("./src/hr");
const mpesa = require("./src/mpesa");

// Routes
app.use("/accounting", accounting);
app.use("/crm", crm);
app.use("/hr", hr);
app.use("/mpesa", mpesa);

const PORT = process.env.PORT || 4000;
app.listen(PORT, () => console.log(`HAC backend running on port ${PORT}`));
EOF

# (You’d add here the rest of backend files: accounting.js, crm_routes.js, hr.js, mpesa.js, etc.
# I can generate each of those into this script if you confirm.)

# === FRONTEND ===
mkdir -p frontend/src/pages
cat > frontend/src/App.jsx <<'EOF'
import { BrowserRouter as Router, Routes, Route } from "react-router-dom";
import CRM from "./pages/CRM";
import Invoices from "./pages/Invoices";

function App() {
  return (
    <Router>
      <Routes>
        <Route path="/crm" element={<CRM />} />
        <Route path="/invoices" element={<Invoices />} />
      </Routes>
    </Router>
  );
}
export default App;
EOF

# === HELM CHART ===
mkdir -p hac-chart/templates
cat > hac-chart/Chart.yaml <<'EOF'
apiVersion: v2
name: hac-system
description: HAC Step 22 Helm chart
version: 0.1.0
EOF

# === DOCS ===
mkdir -p docs
cat > docs/USER_GUIDE.md <<'EOF'
# HAC User Guide
Welcome to HAC Step 22! This guide covers:
- CRM & Sales
- HR & Payroll
- Accounting & Finance
- Client Portal
EOF

# === ROOT FILES ===
cat > README.md <<'EOF'
# HAC System (Step 22)
Full HR, Accounting, CRM, Payroll, and Client Portal system.
EOF

# === GIT SETUP ===
echo "[*] Adding files to git..."
git add .
git commit -m "Initial commit: HAC Step 22"

echo "[*] Adding remote..."
git remote add origin git@github.com:$GITHUB_USER/$REPO_NAME.git

echo "[*] Pushing to GitHub..."
git push -u origin $BRANCH

echo "[*] Done! Check your repo: https://github.com/$GITHUB_USER/$REPO_NAME"
