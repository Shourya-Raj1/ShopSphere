# ShopSphere frontend
Local academic demo for existing shopsphere MySQL schema and Phase 6 accounts. No schema changes required. From PowerShell in this directory:

    py -m venv .venv
    .\.venv\Scripts\python.exe -m pip install -r requirements.txt
    Copy-Item .env.example .env

Edit .env with actual role passwords. Generate a random secret using:

    .\.venv\Scripts\python.exe -c "import secrets; print(secrets.token_hex(32))"

Set FLASK_SECRET_KEY to that value. Run:

    .\.venv\Scripts\python.exe app.py

Visit http://127.0.0.1:5000. Login using the corresponding database account password. Customer 1 and seller 1 are fixed demo identities. Checkout commits real changes to the local database, but payment is simulated. Cart quantity is set, not incremented. Existing cart contents are included; there is no cart-reading privilege in Phase 6, so this starter does not show a live cart total or removal controls. Manager only reads existing manager/inventory views. No admin UI or real payment integration. Keep this app local; do not deploy publicly. Never commit .env.
