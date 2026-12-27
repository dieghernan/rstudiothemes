#' Generate UUIDs
#'
#' @description
#' Generate version 4 universally unique identifiers (UUIDs), randomly or
#' deterministically from a hint.
#'
#' @details
#' This helper generates a
#' [UUID](https://en.wikipedia.org/wiki/Universally_unique_identifier) to
#' identify generated theme versions.
#'
#' @param hint Optional character string or object coercible with
#'   [as.character()], used to derive a reproducible UUID.
#'
#' @returns
#' A [character][base::character] string representing a version 4 UUID.
#'
#' @source Adapted from an unreleased version of `uuid()` from
#'   \CRANpkg{ids}.
#' @references
#' Davis KR, Peabody B and Leach P (2024). "Universally Unique Identifiers
#' (UUIDs)." RFC 9562. \doi{10.17487/RFC9562},
#' <https://www.rfc-editor.org/info/rfc9562>.
#'
#' @family helpers
#' @export
#' @encoding UTF-8
#'
#' @examples
#' # Random UUID.
#' generate_uuid()
#'
#' generate_uuid()
#'
#' # Persistent UUID with `hint`.
#' hint <- "something as seed"
#'
#' generate_uuid(hint)
#'
#' generate_uuid(hint)
generate_uuid <- function(hint = NULL) {
  if (!is.null(hint)) {
    # Hash the whole hint so that hints with a common start remain distinct.
    hash <- cli::hash_md5(paste(as.character(hint), collapse = " "))
    pos <- seq(1, 31, by = 2)
    raw_n <- as.raw(strtoi(substring(hash, pos, pos + 1), base = 16L))
  } else {
    raw_n <- as.raw(sample.int(256L, 16, replace = TRUE) - 1L)
  }

  # Adapted from `ids::uuid()` (development version).
  bytes <- matrix(raw_n, 16, 1)

  # Set the high nibble of the 7th byte to 4.
  bytes[7, ] <- as.raw(0x40) | (bytes[7, ] & as.raw(0xf))
  # Set the two most significant bits of the 9th byte to binary 10, so the high
  # nibble is 8, 9, a or b.
  bytes[9, ] <- as.raw(0x80) | (bytes[9, ] & as.raw(0x3f))

  a <- apply(bytes[1:4, , drop = FALSE], 2, paste, collapse = "")
  b <- apply(bytes[5:6, , drop = FALSE], 2, paste, collapse = "")
  c <- apply(bytes[7:8, , drop = FALSE], 2, paste, collapse = "")
  d <- apply(bytes[9:10, , drop = FALSE], 2, paste, collapse = "")
  e <- apply(bytes[11:16, , drop = FALSE], 2, paste, collapse = "")

  paste(a, b, c, d, e, sep = "-")
}
