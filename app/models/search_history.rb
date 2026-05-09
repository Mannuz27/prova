class SearchHistory < ApplicationRecord
  belongs_to :user
  validates :role, :city, presence: true
end