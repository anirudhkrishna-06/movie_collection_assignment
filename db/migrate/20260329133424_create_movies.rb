class CreateMovies < ActiveRecord::Migration[7.1]
  def change
    create_table :movies do |t|
      t.string :title, null: false
      t.string :director, null: false
      t.integer :release_year, null: false
      t.string :genre, null: false
      t.float :rating, null: false

      t.timestamps
    end

    # Indexes for faster queries
    add_index :movies, :title
    add_index :movies, :director
    add_index :movies, :genre
    add_index :movies, :release_year
  end
end