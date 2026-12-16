require "digest/md5"

# Run attachment analysis and purges before seeding the next record on SQLite.
ActiveJob::Base.queue_adapter = :inline

if Rails.env.development? || (ENV["ADMIN_EMAIL"].present? && ENV["ADMIN_PASSWORD"].present?)
  AdminUser.find_or_create_by!(email: ENV.fetch("ADMIN_EMAIL", "admin@example.com")) do |admin|
    admin.password = ENV.fetch("ADMIN_PASSWORD", "password")
    admin.password_confirmation = ENV.fetch("ADMIN_PASSWORD", "password")
  end
end

catalogue = {
  "Sticker Packs" => [ "Sticker Pack", "Decorate a planner or notebook with this themed sticker set.", 499 ],
  "Plush Toys" => [ "Plush Toy", "A soft collectible for a gift basket or display shelf.", 1999 ],
  "Keychains" => [ "Keychain", "Clip this collectible charm to a backpack or keys.", 799 ],
  "Stationery" => [ "Notebook Set", "Jot down school notes and lists in this matching stationery set.", 1299 ]
}

themes = [ "Park Picnic", "School Day", "Snack Time", "Afternoon Adventure", "Weekend Market" ]
colours = %w[Red Blue Yellow Green Pink]

catalogue.each do |category_name, (item, description, base_price)|
  category = Category.find_or_create_by!(name: category_name)
  category_slug = category_name.parameterize
  old_filename = "#{category_slug}.jpg"
  old_checksum = Digest::MD5.file(Rails.root.join("db/seed_images", old_filename)).base64digest

  themes.each_with_index do |theme, index|
    colours.each do |colour|
      product = Product.find_or_create_by!(name: "#{theme} #{item} (#{colour})") do |product|
        product.category = category
        product.description = "#{description} This #{theme} edition comes in #{colour.downcase}."
        product.price_cents = base_price + (index * 100)
        product.stock = 10 + index
        product.on_sale = index.zero?
      end
      if product.image.attached?
        blob = product.image.blob
        next unless blob.filename.to_s == old_filename && blob.checksum == old_checksum
      end

      filename = "catalogue-#{category_slug}-#{theme.parameterize}-#{colour.downcase}.jpg"
      File.open(Rails.root.join("db/seed_images/catalogue", filename), "rb") do |file|
        product.image.attach(io: file, filename: filename, content_type: "image/jpeg")
      end
    end
  end
end

{
  "AB" => [ "Alberta", 5, 0, 0 ],
  "BC" => [ "British Columbia", 5, 7, 0 ],
  "MB" => [ "Manitoba", 5, 7, 0 ],
  "NB" => [ "New Brunswick", 0, 0, 15 ],
  "NL" => [ "Newfoundland and Labrador", 0, 0, 15 ],
  "NS" => [ "Nova Scotia", 0, 0, 14 ],
  "NT" => [ "Northwest Territories", 5, 0, 0 ],
  "NU" => [ "Nunavut", 5, 0, 0 ],
  "ON" => [ "Ontario", 0, 0, 13 ],
  "PE" => [ "Prince Edward Island", 0, 0, 15 ],
  "QC" => [ "Quebec", 5, 9.975, 0 ],
  "SK" => [ "Saskatchewan", 5, 6, 0 ],
  "YT" => [ "Yukon", 5, 0, 0 ]
}.each do |code, (name, gst, pst, hst)|
  Province.find_or_create_by!(code: code) { |province| province.assign_attributes(name: name, gst: gst, pst: pst, hst: hst) }
end

Page.find_or_create_by!(slug: "about") do |page|
  page.title = "About Shinchan Corner"
  page.body = "We are a fictional Winnipeg gift shop for collectors, with plush toys, stationery, keychains, and stickers."
end
Page.find_or_create_by!(slug: "contact") do |page|
  page.title = "Contact"
  page.body = "For questions about this demonstration store, email hello@example.com."
end
