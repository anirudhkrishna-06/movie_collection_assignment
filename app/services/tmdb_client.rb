require "json"
require "net/http"
require "openssl"

class TmdbClient
  API_BASE_URL = "https://api.themoviedb.org/3".freeze
  IMAGE_BASE_URL = "https://image.tmdb.org/t/p/w500".freeze
  OPEN_TIMEOUT = 3
  READ_TIMEOUT = 4

  def initialize(api_key: ENV["TMDB_API_KEY"])
    @api_key = api_key
  end

  def configured?
    @api_key.present?
  end

  def fetch_movie_details(title:, release_year: nil)
    return nil unless configured?
    return nil if title.blank?

    movie = search_movie(title, release_year)
    return nil unless movie

    credits = get_json("/movie/#{movie.fetch("id")}/credits")
    top_cast = Array(credits&.fetch("cast", [])).first(5).filter_map { |member| member["name"] }

    {
      tmdb_id: movie["id"],
      poster_url: poster_url_for(movie["poster_path"]),
      cast_names: top_cast.join(", ")
    }
  rescue StandardError => e
    Rails.logger.warn("TMDB lookup failed: #{e.class} - #{e.message}")
    nil
  end

  private

  def search_movie(title, release_year)
    params = { query: title }
    params[:year] = release_year if release_year.present?

    response = get_json("/search/movie", params)
    Array(response&.fetch("results", [])).first
  end

  def get_json(path, params = {})
    uri = URI("#{API_BASE_URL}#{path}")
    uri.query = URI.encode_www_form(params.merge(api_key: @api_key))

    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    http.open_timeout = OPEN_TIMEOUT
    http.read_timeout = READ_TIMEOUT
    http.verify_mode = OpenSSL::SSL::VERIFY_PEER

    request = Net::HTTP::Get.new(uri)
    request["Accept"] = "application/json"
    request["User-Agent"] = "MovieCollectionApp/1.0"

    response = http.request(request)
    return nil unless response.is_a?(Net::HTTPSuccess)

    JSON.parse(response.body)
  end

  def poster_url_for(poster_path)
    return nil if poster_path.blank?

    "#{IMAGE_BASE_URL}#{poster_path}"
  end
end
