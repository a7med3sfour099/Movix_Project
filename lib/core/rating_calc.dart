/// TMDB rates from 0 to 10, the app shows 0 to 5 (so the rating is halved).
double toFiveScale(double tmdbRating) => tmdbRating / 2;

String formatRating(double rating) {
  if (rating == 0) return 'NR';
  return toFiveScale(rating).toStringAsFixed(1);
}
