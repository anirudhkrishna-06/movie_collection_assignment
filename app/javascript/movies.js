document.addEventListener("DOMContentLoaded", () => {
  const movieList = document.getElementById("movie-list");
  const flashBox = document.getElementById("flash-box");
  const token = document.querySelector('meta[name="csrf-token"]')?.content;

  function showFlash(message, type = "notice") {
    if (!flashBox) return;

    flashBox.innerHTML = `<p class="flash ${type}">${message}</p>`;
    setTimeout(() => (flashBox.innerHTML = ""), 3000);
  }

  function formatGenre(genre) {
    return genre
      .split("_")
      .map((part) => part.charAt(0).toUpperCase() + part.slice(1))
      .join(" ");
  }

  function renderMovie(movie) {
    return `
      <div class="movie-card" id="movie-${movie.id}">
        <div class="movie-poster-wrap">
          ${movie.poster_url ? `
            <img src="${movie.poster_url}" alt="${movie.title} poster" class="movie-poster">
          ` : `
            <div class="movie-poster movie-poster-fallback">
              <span>${movie.title}</span>
            </div>
          `}

          <div class="movie-card-overlay">
            <span class="movie-chip">${formatGenre(movie.genre)}</span>
            <div class="movie-card-copy">
              <h3>${movie.title}</h3>
              <p>${movie.release_year} • ${movie.director}</p>
            </div>
          </div>
        </div>

        <div class="movie-meta">
          <div class="meta-row">
            <span class="meta-label">Rating</span>
            <span class="meta-value rating-badge">Rating ${movie.rating}/10</span>
          </div>
          ${movie.cast_names ? `
            <div class="meta-row meta-row-stack">
              <span class="meta-label">Top cast</span>
              <span class="meta-value cast-preview">${movie.cast_names}</span>
            </div>
          ` : ""}
        </div>

        <div class="actions">
          <a href="/movies/${movie.id}" class="btn btn-secondary">Details</a>
          <button onclick="editMovie(${movie.id})" class="btn btn-warning">Edit</button>
          <button onclick="deleteMovie(${movie.id})" class="btn btn-danger">Delete</button>
        </div>
      </div>
    `;
  }

  function removeEmptyState() {
    document.getElementById("empty-movie-state")?.remove();
  }

  window.addMovie = async (event) => {
    event.preventDefault();

    const form = document.getElementById("movie-form");
    const formData = new FormData(form);

    const response = await fetch("/movies", {
      method: "POST",
      headers: {
        "X-CSRF-Token": token,
        "Accept": "application/json"
      },
      body: formData
    });

    const data = await response.json();

    if (response.ok) {
      if (movieList) {
        removeEmptyState();
        movieList.insertAdjacentHTML("afterbegin", renderMovie(data.movie));
      }
      showFlash(data.message);
      form.reset();
    } else {
      showFlash(data.errors.join(", "), "alert");
    }
  };

  window.deleteMovie = async (id) => {
    if (!confirm("Are you sure?")) return;

    const response = await fetch(`/movies/${id}`, {
      method: "DELETE",
      headers: {
        "X-CSRF-Token": token,
        "Accept": "application/json"
      }
    });

    const data = await response.json();

    if (response.ok) {
      document.getElementById(`movie-${id}`)?.remove();
      showFlash(data.message);
    }
  };

  window.editMovie = async (id) => {
    const newTitle = prompt("Enter new title:");
    if (!newTitle) return;

    const response = await fetch(`/movies/${id}`, {
      method: "PATCH",
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
        "X-CSRF-Token": token
      },
      body: JSON.stringify({
        movie: { title: newTitle }
      })
    });

    const data = await response.json();

    if (response.ok) {
      document.getElementById(`movie-${id}`).outerHTML = renderMovie(data.movie);
      showFlash(data.message);
    } else {
      showFlash(data.errors.join(", "), "alert");
    }
  };
});
