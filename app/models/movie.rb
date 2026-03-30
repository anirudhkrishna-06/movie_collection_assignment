class Movie < ApplicationRecord
  # Validations
  validates :title, presence: true, length: { minimum: 2 }
  validates :director, presence: true
  enum :genre, {
    action: "action",
    drama: "drama",
    comedy: "comedy",
    thriller: "thriller",
    horror: "horror",
    sci_fi: "sci_fi",
    romance: "romance"
    }
  validates :genre, presence: true
  validates :release_year, presence: true,
                           numericality: { only_integer: true, greater_than: 1800, less_than_or_equal_to: Time.current.year }

  validates :rating, presence: true,
                     numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 10 }

  # Optional: Normalize data
  before_save :capitalize_fields

  def cast_list
    cast_names.to_s.split(",").map(&:strip).reject(&:blank?)
  end

  private

  def capitalize_fields
    self.title = title.titleize
    self.director = director.titleize
  end
end
