# FIGULEXORA — LANDMARK VISUAL SPECIFICATIONS

**Milestone:** M3.0 · **Type:** Read-only visual specifications · **Classification:** CONDITIONALLY COMPLETE

## Design Principle

Each of the six landmarks has a **unique, recognizable visual identity** that belongs naturally within the same illustrated tropical adventure world. No generic circles or plain white marker pills. Each landmark's structure, color, and surrounding environment communicate "this is a destination worth visiting" and "this landmark has a unique identity."

The six landmark IDs are preserved exactly: `crash`, `simile`, `metaphor`, `personification`, `mastery`, `home`.

## 1. crash (Crash Site)

**Visual concept:** Crashed aircraft/vehicle destination sign — an adventure crash site.

**Color palette:**
- Accent: Burnt orange (#C62828) or charcoal grey
- Background: Weathered wood brown (#D79B11)
- Highlight: Safety yellow (#FFEB3B) for caution stripes

**Main structure:**
- Wooden signboard post (1.5m tall)
- Stylized crashed aircraft/vehicle silhouette at top
- "CRASH SITE" label in readable typography
- Weathering effects (faded paint, rust streaks)

**Surrounding environment:**
- Crash site clearings — trampled grass, scattered debris
- Near beach or hillside depending on world_pos: crash at (−7.4, 0.868, −3.2)

**Marker integration:**
- Signboard at projected 2D map point
- Base width 0.8m, height 1.5m — readable at gameplay scale
- Shadow beneath sign for depth

**Visibility:** Recognizable at reduced map scale; sufficient contrast against tropical environment.

**Adventure path relationship:** Entry point; pathway leads FROM crash TO simile.

---

## 2. simile (Simile)

**Visual concept:** Poetry/inscription destination sign — "first lesson" of the adventure.

**Color palette:**
- Accent: Royal purple (#673ABD) or deep teal (#00838F)
- Background: Light parchment (#F5F5DC)
- Highlight: Gold (#FFD700) decorative border

**Main structure:**
- Parchment-style scroll sign on wooden post
- "SIMILE" in elegant but readable typography
- Decorative border illustrating poetic motif

**Surrounding environment:**
- First waypoint on pathway from crash site
- Gentle trail leading FROM crash TO simile
- Educational-themed vegetation

**Marker integration:**
- Sign 1.2m tall — narrower than crash (1.5m), distinguishes as "first lesson"
- Distinct purple/teal color from crash's orange

**Adventure path relationship:** Path: crash → simile → metaphor → personification → mastery → home.

---

## 3. metaphor (Metaphor)

**Visual concept:** Story/meaning destination sign — second educational landmark.

**Color palette:**
- Accent: Teal (#009688) or deep green (#4CAF50)
- Background: Light wood (#FFCE9A)
- Highlight: White for clarity

**Main structure:**
- Compass/meaning sign — compass rose combined with text
- "METAPHOR" in clear typography
- Small illustrative elements (open book, quill pen)

**Surrounding environment:**
- Pathway from simile TO metaphor
- Educational environment markers
- Mixed vegetation transition zone

**Marker integration:**
- Sign 1.3m tall — taller than simile, shorter than personification
- Teal/green color distinguishes from simile's purple and personification's orange

**Adventure path relationship:** Between simile and personification in the sequence.

---

## 4. personification (Personification)

**Visual concept:** Creation/bringing-to-life destination sign — third educational milestone.

**Color palette:**
- Accent: Deep orange (#FF9800) or warm amber
- Background: Light wood (#FFE0B2)
- Highlight: Cream (#FFF5E6)

**Main structure:**
- Creation altar/monument sign
- "PERSONIFICATION" in bold typography
- Small figurine or symbolic element at top

**Surrounding environment:**
- Personification zone — richer vegetation, more detailed
- Pathway FROM metaphor TO personification
- More elaborate environmental decorations

**Marker integration:**
- Sign 1.4m tall — progressively taller through the sequence
- Orange/amber color distinguishes from metaphor's teal and mastery's blue

**Adventure path relationship:** Between metaphor and mastery.

---

## 5. mastery (Mastery)

**Visual concept:** Completion/mastery destination sign — final educational landmark before home.

**Color palette:**
- Accent: Deep blue (#1976D2) or indigo (#3F51B5)
- Background: Dark wood (#5D4037)
- Highlight: Light blue (#BBDEFB)

**Main structure:**
- Completion monument/gateway sign
- "MASTERY" in bold, accomplished typography
- Laurel or completion symbol element

**Surrounding environment:**
- Mastery zone — most developed area of the map
- Pathway FROM personification TO mastery
- Most detailed vegetation and decorations in this zone

**Marker integration:**
- Sign 1.5m tall — tallest of the educational landmarks
- Deep blue color distinguishes from personification's orange and home's green

**Adventure path relationship:** Between personification and home — the penultimate destination.

---

## 6. home (Home/Finaile)

**Visual concept:** Home/base destination sign — the adventure's finale/completion.

**Color palette:**
- Accent: Forest green (#2E7D32) or sage green (#A5D6A7)
- Background: White/cream (#FFFFFF)
- Highlight: Dark green (#1B5E20)

**Main structure:**
- Home/base arch/gateway sign
- "HOME" in large, welcoming typography
- Small house/icon element at top

**Surrounding environment:**
- Home zone — most complete, developed area
- Pathway FROM mastery TO home (final journey)
- Most complete environmental storytelling
- Subtle "finished" indicators (completed marks, victory symbols)

**Marker integration:**
- Sign 1.6m tall — tallest of all (celebratory finale)
- Green color distinguishes from mastery's blue and personification's orange

**Adventure path relationship:** Final destination — adventure complete upon reaching home.

---

## Visual Distinction Between Landmarks

Each landmark sign is visually distinct through **all three** variables:

| Landmark | Height | Color Position | Structure Type |
|---|---|---|---|
| crash | Largest (entry) | Orange/charcoal | Wooden signboard + aircraft |
| simile | Medium-narrow | Purple/teal | Parchment scroll |
| metaphor | Medium-tall | Teal/green | Compass/meaning sign |
| personification | Tall | Orange/amber | Creation altar |
| mastery | Tallest educational | Deep blue | Completion monument |
| home | Tallest overall | Forest green | Home arch/gateway |

**Color progression through sequence:** Orange → Purple → Teal → Orange → Blue → Green  
(Each is distinct position on the color wheel; no two are adjacent/similar hues)

**Height progression:** crash > home > mastery > personification > metaphor > simile  
(crash is entry/tallest; home is finale/tallest; educational others progressive)

**Structure type uniqueness:** Each has a different main structure type, ensuring instant visual identification even without reading labels.

---

## Pathway Integration

**Each landmark sign faces the next landmark** in the sequence, with subtle cues:
- Sign orientation toward next landmark
- Pathway edge markers indicating direction
- Color progression (each landmark's accent color appears along pathway)
- Distance markers (how far to next landmark)

**The pathway tells a story** of progression from crash site to adventure completion, not just connecting points.

---

## Do Not

- Replace existing landmark IDs (crash, simile, metaphor, personification, mastery, home)
- Remove or rename any landmark
- Use generic grey circles or plain white marker pills as final visual identity
- Modify landmark world positions from adventure_map_3d.gd hardcoded values
- Change navigation destinations, progression requirements, or save-data compatibility

---

**Classification:** CONDITIONALLY COMPLETE — visual specifications are documented; implementation requires explicit approval and cannot begin until authorized.