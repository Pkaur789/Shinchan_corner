class Page < ApplicationRecord
  validates :slug, inclusion: { in: %w[about contact] }, uniqueness: true
  validates :title, :body, presence: true
end
