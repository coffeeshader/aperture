#!/usr/bin/env nu

def name-key [name: string] {
  $name
  | str replace --all --regex r#'[\p{P}+]'# ' '
  | str trim
  | str replace --regex r#'(?i)^(the |an |a )'# ''
  | str lowercase
}

def sort-playlist [text: string] {
  let eol = if ($text | str contains "\r\n") { "\r\n" } else { "\n" }
  let bom = if ($text | str starts-with "\u{FEFF}") { "\u{FEFF}" } else { '' }
  mut header = []
  mut pending = []
  mut tracks = []

  # A path ends a track. Keep the comments and tags leading up to it together.
  for line in ($text | str replace --regex '^\x{FEFF}' '' | lines) {
    let tag = ($line | str trim)
    if $tag =~ '(?i)^#EXT-X-' {
      error make 'Cannot sort HLS playlists: segment order matters'
    }
    if $tag =~ '(?i)^#EXTM3U\b' and ($header | is-not-empty) {
      error make 'Expected a single #EXTM3U at the start of the playlist'
    }
    if $tag =~ '(?i)^#(EXTM3U\b|EXTENC:|PLAYLIST:)' {
      if ($tracks | is-not-empty) or ($pending | any {|l| $l =~ '(?i)^\s*#EXT' }) {
        error make 'Misplaced M3U header'
      }
      $header ++= [...$pending $line]
      $pending = []
      continue
    }
    if $tag =~ '(?i)^#EXTINF' {
      if $tag !~ '(?i)^#EXTINF:\s*-?\d+(\.\d+)?(\s+[^,]*)?,' or ($pending | any {|l| $l =~ '(?i)^\s*#EXTINF' }) {
        error make 'Malformed or repeated #EXTINF before a track'
      }
    }
    if $tag == '' or ($tag | str starts-with '#') {
      $pending ++= [$line]
      continue
    }

    let parsed = ($line | path parse)
    $tracks ++= [{
      entry: ([...$pending $line] | str join $eol)
      album: (name-key ($parsed.parent | path basename))
      artist: ($parsed.parent | path dirname)
      track: $parsed.stem
    }]
    $pending = []
  }

  if ($pending | any {|l| $l =~ '(?i)^\s*#EXT' }) {
    error make 'Missing track path after M3U metadata'
  }
  if ($tracks | is-empty) { return $text }

  let sorted = ($tracks | sort-by --natural --ignore-case album artist track | get entry)
  let body = ([...$header ...$sorted ...$pending] | str join $eol)
  let ending = if ($text | str ends-with "\n") { $eol } else { '' }
  $bom + $body + $ending
}

def main [playlist: path] {
  let playlist = ($playlist | path expand --strict)
  if ($playlist | path type) != 'file' { error make 'Expected a playlist file' }
  let text = (open --raw $playlist | collect)
  if ($text | describe) != 'string' or ($text | str contains "\u{0}") {
    error make 'Expected a UTF-8 M3U playlist'
  }
  let sorted = (sort-playlist $text)
  if $sorted == $text { return }

  # A sibling allows a single rename without a cross-filesystem copy.
  let tmp = (mktemp --tmpdir-path ($playlist | path dirname) '.sort-m3u.XXXXXXXX')
  try {
    $sorted | save --raw --force $tmp
    ^chmod $"--reference=($playlist)" $tmp
    ^mv --force --no-copy --no-target-directory $tmp $playlist
  } catch {|err|
    rm --force --permanent $tmp
    error make $err
  }
}
