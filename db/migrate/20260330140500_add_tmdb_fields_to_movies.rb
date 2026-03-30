class AddTmdbFieldsToMovies < ActiveRecord::Migration[7.1]
  def change
    add_column :movies, :tmdb_id, :integer
    add_column :movies, :poster_url, :string
    add_column :movies, :cast_names, :text

    add_index :movies, :tmdb_id
  end
end
