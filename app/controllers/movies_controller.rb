class MoviesController < ApplicationController
  skip_before_action :authenticate_user!, only: [:index]
  before_action :set_movie, only: [:show, :edit, :update, :destroy]

  # GET /movies
  # HomePage (SPA entry point)
  def index
    @movies = Movie.order(created_at: :desc)

    respond_to do |format|
      format.html # index.html.erb (initial load)
      format.json { render json: @movies }
    end
  end

  # GET /movies/:id
  def show
    respond_to do |format|
      format.html
      format.json { render json: @movie }
    end
  end

  # GET /movies/new
  def new
    @movie = Movie.new
  end

  # GET /movies/:id/edit
  def edit
  end

  # POST /movies
  def create
    @movie = Movie.new(movie_params)
    enrich_movie_from_tmdb(@movie)

    respond_to do |format|
      if @movie.save
        format.html do
          redirect_to root_path, notice: "Movie added successfully!"
        end

        format.json do
          render json: {
            message: "Movie added successfully!",
            movie: @movie
          }, status: :created
        end
      else
        format.html { render :new, status: :unprocessable_entity }

        format.json do
          render json: {
            errors: @movie.errors.full_messages
          }, status: :unprocessable_entity
        end
      end
    end
  end

  # PATCH/PUT /movies/:id
  def update
    @movie.assign_attributes(movie_params)
    enrich_movie_from_tmdb(@movie) if @movie.will_save_change_to_title? || @movie.will_save_change_to_release_year?

    respond_to do |format|
      if @movie.save
        format.html do
          redirect_to root_path, notice: "Movie updated successfully!"
        end

        format.json do
          render json: {
            message: "Movie updated successfully!",
            movie: @movie
          }, status: :ok
        end
      else
        format.html { render :edit, status: :unprocessable_entity }

        format.json do
          render json: {
            errors: @movie.errors.full_messages
          }, status: :unprocessable_entity
        end
      end
    end
  end

  # DELETE /movies/:id
  def destroy
    @movie.destroy

    respond_to do |format|
      format.html do
        redirect_to root_path, notice: "Movie deleted successfully!"
      end

      format.json do
        render json: {
          message: "Movie deleted successfully!",
          movie_id: @movie.id
        }, status: :ok
      end
    end
  end

  private

  # Callback to find movie
  def set_movie
    @movie = Movie.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: "Movie not found!"
  end

  def delete
    @movie = Movie.find(params[:id])
  end

  # Strong parameters
  def movie_params
    params.require(:movie).permit(:title, :director, :release_year, :genre, :rating)
  end

  def enrich_movie_from_tmdb(movie)
    details = TmdbClient.new.fetch_movie_details(
      title: movie.title,
      release_year: movie.release_year
    )

    if details.present?
      movie.assign_attributes(details)
    else
      movie.assign_attributes(tmdb_id: nil, poster_url: nil, cast_names: nil)
    end
  end
end
