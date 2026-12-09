# ESP Ra.De. graphics catalog

Browse the current sprite, animation, screen-art and background reconstruction at
https://coldnightwarmth.github.io/esprade/.

Use **Inspect** to view native frames and recovered sequences. The download icon
exports a single frame as PNG or an animation as a looping GIF. Multiple selected
states are packaged in a ZIP. All states start selected; All, None, and dragging
across checkboxes make selection quick.

This is a work-in-progress reconstruction catalog, not a claim of complete game
coverage. Graphics remain at native pixel resolution. GIF timing is rounded to
centiseconds; GIFs allow at most 256 colors per frame. The original PNGs remain
available in the inspector. Game artwork belongs to its respective rights holders.

This repository contains the current static publication. Exact duplicate image
files share a content-addressed path. ROM archives and local research manifests
are not part of the site. GIF encoding uses gifenc 1.0.3 (MIT; license in `vendor/`).

The gallery loads a compressed catalog index. Additional lossless PNGs are served from the content-addressed image files on the `catalog-images` branch of this repository.

ESP Ra.De. Psi additions share this catalog. **Original arcade**, **Psi**, and
**Shared** filters distinguish provenance. The first Psi extraction includes
5,051 new unique images, with one existing original image reused, plus audio,
recovered scripts, animation metadata, saved-state data, and 724 native graphics
and palette arrays. Repeated image uses share one record with their source
locations retained under `psi_uses`.

Audio has playback controls; the tutorial movie loads only when requested.
Large media is split into checked, lossless parts and reassembled in the browser.
Source-view HTML is served on Pages; other media is content-addressed on the
`catalog-images` branch. Console keys and encrypted game packages are not included.
Native draw previews identify their recovered geometry and palette state;
unresolved native arrays are available as exact data without speculative artwork.
Extraction and a playable native Psi port are separate milestones: the native
Psi gameplay and menu integration remains in progress.
