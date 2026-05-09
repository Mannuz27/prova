class SavedSearch < ApplicationRecord
  belongs_to :user
  validates :role, :city, presence: true
  validates :role, uniqueness: { scope: [:user_id, :city], message: "già salvata per questa città" }
end