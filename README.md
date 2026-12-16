# Shinchan Corner

A fictional Winnipeg collectibles shop built with Ruby 3.3.8, Rails 7.2, SQLite, ActiveAdmin, and Devise.

## Start in VS Code with WSL

Extract the ZIP into a new folder and open the extracted `shinchan_corner` folder in VS Code. Run these commands in the WSL terminal:

```bash
bundle config set --local path "$HOME/.local/share/shinchan-corner/bundle"
bundle install
bundle exec rails db:prepare
bundle exec rails db:seed
bundle exec rails server -b 127.0.0.1 -p 3002
```

- Storefront — http://127.0.0.1:3002/
- ActiveAdmin — http://127.0.0.1:3002/admin
- Fresh local admin account — `admin@example.com` / `password`

The seed creates 100 products, four categories, 13 provinces and territories, and About and Contact pages. It adds a different illustrative sample photo to each of the 100 products. Rerunning the seed replaces the four older repeated seed images when their filenames and checksums match and keeps images you uploaded yourself. The built-in photos load at their prepared size. Resizing images uploaded in ActiveAdmin requires ImageMagick. On Debian/Ubuntu, install it with `sudo apt-get install imagemagick` if neither `magick` nor `convert` is available.

## Update the photos in an existing copy

To keep your existing local database, stop Rails and copy these paths from this archive to the same paths in your current project:

- `db/seed_images/catalogue/`
- `db/seeds.rb`
- `app/helpers/application_helper.rb`
- `app/assets/stylesheets/storefront.scss`
- `app/views/storefront/_product.html.erb`
- `app/views/storefront/show.html.erb`

From the current project, run `bundle exec rails db:seed` and restart Rails. The seed only replaces a previous stock photo when its stored filename and checksum match the old sample. It does not overwrite an existing customer, order, or admin-uploaded photo.

## What to demonstrate

| Rubric items | Where to show them |
|---|---|
| 1.1, 1.2, 1.3, 1.4, 1.5, 1.6 | Admin sign-in, product CRUD and image replacement, About/Contact page editing, category assignment, and the 100-product seed |
| 2.1–2.6 | Homepage, categories, product details, On Sale/New Arrivals, 12-per-page pagination, and search with a category |
| 3.1.1, 3.1.2, 3.1.3 | Add two products, edit one quantity, remove the other, sign in, enter a shipping address, review taxes, and place the order |
| 3.1.4, 3.1.5, 3.2.1 | Register a customer with a username and password, save an address, and expand an order in order history |
| 3.2.3, 3.3.2 | Edit a tax rate or a product price in ActiveAdmin, then reopen the original invoice and show that the saved amounts are unchanged |
| 4.1.2–4.1.7 | Show the shared design across pages, three-level breadcrumbs, product/invoice partials, SCSS, and Bootstrap grid and menu. Include checkout at desktop and phone widths. |
| 4.2.1–4.2.5 | Demonstrate invalid input, one-to-many category products, many-to-many Collections, one-time cart confirmation, and the two image sizes |
| 5.2, 5.4 | Update an image in Admin Products and run `bundle exec rubocop` |
| 5.5 | Run the customer account browser tests with Chrome installed and show the successful and failed sign-in scenarios |

The checkout calculates GST, PST/QST/RST, or HST for the selected Canadian province or territory. This is a class store with free shipping. The invoice copies the shipping address, product names, unit prices, tax rates, and amounts so a catalogue edit does not rewrite history.

### Stripe test payments · 3.2.2 and 3.3.1

Use a Stripe test secret key and a test webhook signing secret. Keep both in your local environment. Subscribe the webhook endpoint `/stripe/webhook` to `checkout.session.completed`. For a local demo, start a Stripe CLI listener first to obtain its signing secret.

```bash
stripe listen --events checkout.session.completed --forward-to localhost:3002/stripe/webhook
```

Set `STRIPE_SECRET_KEY` and `STRIPE_WEBHOOK_SECRET` in your Rails terminal before starting Rails. On a new invoice, click **Pay with Stripe (test mode)**. Complete Stripe's test checkout and refresh the invoice to see **Paid**. In Admin → Orders, open that order and click **Mark as shipped**. Keep the Stripe test dashboard open to show the session ID. Without test credentials, you can show checkout and invoices locally. An order stays **New** until its signed payment event arrives.

### Docker and S3 · 5.3 and 5.7

With Docker installed, set a fresh secret and a strong admin password in your terminal. The password entered below is hidden.

```bash
export SECRET_KEY_BASE="$(ruby -rsecurerandom -e 'print SecureRandom.hex(64)')"
export ADMIN_EMAIL="your-admin@example.com"
read -rsp 'Admin password: ' ADMIN_PASSWORD
echo
export ADMIN_PASSWORD
APP_PORT=3002 docker compose up --build
```

Open http://127.0.0.1:3002/. The entrypoint prepares and seeds the SQLite database. Docker Compose keeps the database and local uploads in its named volume. Stop the local Rails server first if it already uses this port.

For S3, set `AWS_REGION`, `AWS_S3_BUCKET`, and the AWS credentials permitted for that bucket in the deployment environment before starting a new instance. Seed new production data after configuring S3. Demonstrate the uploaded object in the bucket and its image in the store. Existing local blobs keep their original service until reuploaded or migrated.

For a hosted Docker demo, place this service behind a TLS reverse proxy and set `ALLOW_LOCAL_HTTP=0` and `ASSUME_SSL=1`. Keep SQLite on persistent storage and confirm the public hostname, seed, image upload, and Stripe callback from outside the host. Compose contains an automatic restart policy.

## Verification commands

```bash
bundle exec rails test
bundle exec rubocop
bundle exec rails test:system
```

The first command exercises Rails requests and checks address validation, cart editing, order history and authorization, the admin routes, product uploads, and signed webhook handling. The third command requires Chrome/Chromium and a matching Selenium driver.

## Evidence still needed for a final mark

JP verifies the score. Use your original Git history for 5.1, including the required commit count, branches, merges, and remote. This export has no Git history. Run final markup and responsive checks with JP. Actual Docker operation, S3, Stripe test checkout, and public hosting require a live demo. Third-party scraping/data import (1.7 and 1.8) are optional alternatives in the scoring menu and are not implemented. The earlier milestone credits and any deductions come from JP’s marking sheet.

## Final marking checklist

These totals are a demonstration plan. JP confirms the marks and any milestone adjustments.

| Demonstration | Rubric items | Change from the previous estimate |
|---|---|---:|
| Local features already counted, with both starred deductions | See the table above | 68 starting estimate |
| Model validations | 4.2.1 | +5 if approved, including removal of the 3-mark deduction |
| Stripe test card checkout and paid-to-shipped transition | 3.3.1, 3.2.2 | +8 |
| Run the working seeded store in local Docker | 5.7 | +4 |
| Upload a product image via ActiveStorage to AWS S3 | 5.3 | +4 |
| Validate rendered HTML, demonstrate consistent design, Bootstrap and responsive checkout | 4.1.1, 4.1.2, 4.1.6, 4.1.7 | +12 |
| Demonstrate passing customer browser tests | 5.5 | +4 |

This route reaches an estimated 105 before milestone adjustments if every listed item is awarded. It leaves the Git-history deduction in place. To get the Git-history marks, show authentic commits and branches from the project timeframe and the real merges JP asks for. A fresh repository upload gives JP the source.

## GitHub Actions evidence

After pushing to `main`, open **Actions → CI** on GitHub. The workflow runs the Rails tests and headless browser tests and builds and starts the production container. The Docker job checks the health endpoint, a rendered storefront and the seeded catalogue. For 5.7, also be ready to launch the storefront locally with the Docker commands above. Stripe, S3 and public hosting demos require their own configured environments.
