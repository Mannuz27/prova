class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :omniauthable, omniauth_providers: [:google_oauth2]

  has_many :saved_searches, dependent: :destroy
  has_many :password_histories, dependent: :destroy
  has_many :search_histories, dependent: :destroy
  
  PASSWORD_HISTORY_LIMIT = 3

  validates :password,
    format: {
      with: /\A(?=.*[A-Z])(?=.*[0-9])(?=.*[^A-Za-z0-9]).{8,}\z/,
      message: "deve contenere almeno 8 caratteri, una maiuscola, un numero e un carattere speciale",
      allow_blank: true
    }

  validate :password_not_same_as_current, if: :password_changing?
  validate :password_not_in_history,      if: :password_changing?

  after_update :save_password_history, if: :saved_change_to_encrypted_password?

  def self.from_omniauth(auth)
    where(provider: auth.provider, uid: auth.uid).first_or_create do |user|
      user.email    = auth.info.email
      user.password = Devise.friendly_token[0, 20]
      user.name     = auth.info.name
    end
  end

  private

  def password_changing?
    password.present?
  end

def password_not_same_as_current
  return if password.blank?

  if valid_password?(password)
    errors.add(:password, "non può essere uguale alla password attuale")
  end
end

  def password_not_in_history
    password_histories.last(PASSWORD_HISTORY_LIMIT).each do |ph|
      if BCrypt::Password.new(ph.password_digest) == password
        errors.add(:password, "è stata già usata di recente, sceglierne una nuova")
        break
      end
    end
  end

  def save_password_history
    password_histories.create!(password_digest: encrypted_password)
    old = password_histories.order(:created_at).first
    old.destroy if password_histories.count > PASSWORD_HISTORY_LIMIT
  end
end