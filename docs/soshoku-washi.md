# Soshoku: A Day-and-Night Reading Palette

Nov 27, 2026 · @Thomas Quan

## The pitch

Soshoku is a family of ink-on-paper themes that keeps you reading from a sunlit window to a lights-off bedroom. By day, Washi sets soft sumi-ink text (#2C2825) on an unbleached washi ground (#DFD3BA). At night, Sumi swaps in the same page with the lamp turned down: ash-gray paper (#BDBAB3) that gives off a third less light than the day editor, with brighter ink (#403C37) to match. For a true dark room, Ryū sets the same pigments on Kanagawa Dragon's ground (#181616), inspired by wisteria at night in Kyoto. Washi color codes with traditional Japanese pigments instead of neon. Body text measures 9.9:1 by day and 5.7:1 at night, and every code color that carries meaning clears the 4.5:1 accessibility minimum in Washi (Sumi brightens them to ~3.5:1 for dim-room readability, while Ryū keeps every token above 4.5:1 on its dark ground).

## The problem

Most editor themes force a daily choice: a bright light theme for the day and a dark theme for the night. The research behind this palette points at three separate causes of strain, and neither is fixed by simply switching modes.

- **Glare from stark white.** Pure white (#FFFFFF) is the brightest thing in a dim room, so it fights the darkness around it.
- **Harsh edges from pure black.** Black text on white creates the strongest possible edge contrast, which the research calls halation and links to tired eyes in long sessions.
- **Bloom in dark themes.** Light letters on a dark ground can blur or glow in a dim room, and thin letterforms can look washed out.

The goal was a single theme that avoids both extremes, so day and night reading use the same palette.

## The discovery

The research came in two rounds: first a search for Japanese paper and ink tones that suit comfortable reading, then a search for one theme that works in both bright and dark rooms.

**Round 1: four traditional paper and ink pairings**

| Name                           | Kanji  | Best for                              | Background | Text                  | Effect                                             |
| ------------------------------ | ------ | ------------------------------------- | ---------- | --------------------- | -------------------------------------------------- |
| Kinari (unbleached cream)      | 生成り | All-around reading, day and dim light | #F4EFE6    | #2B2B2B (Sumi)        | Resembles natural washi and Midori MD paper        |
| Torinoko (eggshell, warm buff) | 鳥の子 | Low light, evenings                   | #EFE3CE    | #332E2A (Kogecha)     | Deeper yellow-beige undertone                      |
| Usukō (pale incense, sepia)    | 薄香   | Very dim rooms, night                 | #E5D7C1    | #2E2925 (Kurocha)     | Rich parchment tone that tempers screen brightness |
| Keshizumi (soft charcoal)      | 消炭   | Pitch-black rooms, dark mode          | #242220    | #DCD5C9 (Kinari text) | Avoids pure OLED black, keeps text warm            |

Three practical tips came with it:

- Avoid pure black text. A soft charcoal such as Sumi (#2B2B2B) reduces harsh edge contrast.
- Prefer matte, uncoated, cream-tinted paper for anything physical: Midori MD, Tomoe River (Cream) or LIFE Noble.
- In dark mode, thin serif strokes (Mincho) can look washed out, so slightly heavier strokes or a clean Gothic sans help. This came from Reddit users in r/LearnJapanese, as reported by the search answer.

**Round 2: one palette for every light level**

The second search recommended pairing Soshoku (素色, raw unbleached parchment, #E8DEC8) with Sumi-iro (墨色, deep charcoal ink, #2C2825). The logic is a middle-ground tone: bright enough for sunlit rooms, muted enough not to blind you at night. It rules out the extremes on both sides: pure white glares in the dark, and a deep sepia such as #D5C2A5 looks muddy in sunlight.

| Role                     | Traditional name           | Hex     |
| ------------------------ | -------------------------- | ------- |
| Editor background        | Soshoku (raw fiber)        | #E8DEC8 |
| Body text                | Sumi-iro (charcoal ink)    | #2C2825 |
| Sidebar, chrome, margins | Usukō (pale incense)       | #DFD3BA |
| Muted text, line numbers | Hai-iro (warm ash)         | #787065 |
| Selection, highlight     | Kuchinashi (soft gardenia) | #D8C39E |
| Accent, cursor, links    | Bengara (iron oxide red)   | #9E4737 |

The search answer gave three reasons it works everywhere: lower peak screen luminance than white (it claimed about 20%), high ink contrast (it claimed 11.4:1), and no halation because the text is dark ink on a matte, warm ground. Section "What the research supports" checks these claims.

## The palette

The final palette keeps the six roles and traditional names from the research, but moves several values darker so that every piece of text clears accessibility contrast on the deeper ground. Contrast is measured against the editor background (#DFD3BA) unless noted.

| Role                               | Traditional name           | Research hex | Final hex | Contrast        | What changed                                                            |
| ---------------------------------- | -------------------------- | ------------ | --------- | --------------- | ----------------------------------------------------------------------- |
| Editor background                  | Soshoku (raw fiber)        | #E8DEC8      | #DFD3BA   | n/a             | Chosen over the research value for a deeper parchment feel              |
| Body text                          | Sumi-iro (charcoal ink)    | #2C2825      | #2C2825   | 9.85:1          | Unchanged                                                               |
| Chrome (sidebar, tabs, status bar) | Usukō (pale incense)       | #DFD3BA      | #D5C8AB   | 8.82:1 for text | Shifted down so chrome still sits apart from the new ground             |
| Muted text, comments               | Hai-iro (warm ash)         | #787065      | #554D43   | 5.6:1           | Research value measured only 3.29:1 on the final ground                 |
| Line numbers                       | Hai-iro (warm ash)         | #787065      | #6F675A   | 3.76:1          | Lighter on purpose, since they are reference, not prose                 |
| Selection                          | Kuchinashi (soft gardenia) | #D8C39E      | #CDB682   | 7.38:1 for text | Deepened so a selection is visible on the darker ground                 |
| Accent, cursor, links              | Bengara (iron oxide red)   | #9E4737      | #913F2F   | 4.79:1          | Research value measured 4.15:1 on the final ground                      |
| Menus and popovers                 | Soshoku (raw fiber)        | n/a          | #E8DEC8   | n/a             | The original research background, reused to lift menus above the editor |

On brightness, #DFD3BA has a relative luminance of 0.66 against 1.0 for white, so it emits roughly a third less light than a white page.

## Syntax colors

Code is colored with traditional Japanese pigment hues, each darkened until it reached at least 4.5:1 against the ground. The research supplied the base palette only, so I chose these hues and hex values myself, taking the pigment names from the same color tradition.

| Code role                                | Pigment                     | Hex     | Contrast |
| ---------------------------------------- | --------------------------- | ------- | -------- |
| Variables, plain text                    | Sumi-iro (ink)              | #2C2825 | 9.85:1   |
| Comments (italic)                        | Hai-iro (warm ash)          | #554D43 | 5.60:1   |
| Functions, constructors, links           | Ai (indigo)                 | #2F5278 | 5.45:1   |
| Operators, punctuation                   | Warm ink                    | #5A5148 | 5.24:1   |
| Keywords                                 | Fuji (wisteria)             | #5F4A7C | 5.14:1   |
| Types, enums, regex                      | Rokushō (verdigris)         | #2F5E54 | 4.97:1   |
| Strings                                  | Matsuba (pine)              | #425F2D | 4.87:1   |
| Constants, booleans, tags, headings      | Bengara (iron oxide red)    | #913F2F | 4.79:1   |
| Escapes, special variables, preprocessor | Kakitsubata (iris plum)     | #7A4A6E | 4.67:1   |
| Numbers, attributes                      | Kuchiba (fallen-leaf ochre) | #7F5110 | 4.59:1   |
| Properties                               | Slate                       | #476069 | 4.50:1   |

One deliberate exception: inline predictions are drawn fainter (3.76:1) so they read as suggestions, not code.

## Sumi: the lights-off variant

In daylight the washi ground works as intended, but with the room lights off it is still the brightest thing in view. Sumi keeps the ink-on-paper idea and turns the page down instead of inverting it.

**What changed and why**

- **Less light.** The editor ground drops to a relative luminance of 0.49, which is 33% below the shipped day editor (#E8DEC8, 0.74), 25% below the day ground (#DFD3BA, 0.66) and 51% below white.
- **Less yellow.** Kept at full warmth, the cream "glowed" at night. The ground is near-neutral with only a faint warm tint, so it reads like ash-toned paper rather than lit parchment.
- **Warm interaction tones.** Selection, drag-and-drop and hover keep the day theme's cream (a dimmed Kuchinashi), so a selected or dragged line reads as warm highlight on gray paper instead of gray on gray. The selection is set to the same luminance as the page and differs by hue alone, like a highlighter stroke. A darker selection would push code colors below Zed's minimum highlight contrast (APCA Lc 45), and Zed then repaints that text in a lighter color.
- **Brighter ink.** Body text moves from #2C2825 to #403C37 so identifiers stay readable against the dimmed page.
- **Same pigments, brighter.** Every code role keeps its pigment hue but brightens toward the day palette (~3.5:1), so colors read clearly on the gray instead of going muddy.

**Palette** (contrast against the editor ground #BDBAB3 unless noted)

| Role                                   | Washi hex         | Sumi hex          | Contrast                  |
| -------------------------------------- | ----------------- | ----------------- | ------------------------- |
| Editor background                      | #E8DEC8           | #BDBAB3           | n/a                       |
| Chrome (sidebar, tabs, status bar)     | #DFD3BA           | #B4B1AA           | 7.85:1 for text           |
| Menus and popovers                     | #EEE6D3           | #C6C3BC           | n/a                       |
| Active line                            | #DDD1B6           | #B6B3AC           | n/a                       |
| Body text                              | #2C2825           | #403C37           | 5.65:1                    |
| Muted text, comments                   | #5F574D           | #3D3B38           | 5.76:1 (5.21:1 on chrome) |
| Line numbers, predictions              | #7A7164           | #55524E           | 4.01:1                    |
| Selection, drag and drop, highlights   | #D8C39E           | #CAB98F           | 8.68:1 for text           |
| Hover / pressed (lists, tabs, buttons) | #D5C8AB / #CBBD9E | #B4AA96 / #AC9F88 | n/a                       |
| Borders                                | #C4B796           | #9B9891           | n/a                       |
| Accent, cursor, links                  | #9E4737           | #6D3C33           | 4.62:1                    |

**Syntax colors**

| Code role                                | Pigment                     | Hex     | Contrast |
| ---------------------------------------- | --------------------------- | ------- | -------- |
| Variables, plain text                    | Sumi-iro (ink)              | #403C37 | 5.65:1   |
| Comments (italic)                        | Hai-iro (warm ash)          | #3D3B38 | 5.76:1   |
| Operators, punctuation                   | Warm ink                    | #565350 | 3.94:1   |
| Numbers, attributes                      | Kuchiba (fallen-leaf ochre) | #7F5110 | 3.51:1   |
| Keywords                                 | Fuji (wisteria)             | #675087 | 3.53:1   |
| Escapes, special variables, preprocessor | Kakitsubata (iris plum)     | #7C4B6F | 3.50:1   |
| Functions, constructors, links           | Ai (indigo)                 | #365D89 | 3.51:1   |
| Strings                                  | Matsuba (pine)              | #476236 | 3.53:1   |
| Constants, booleans, tags, headings      | Bengara (iron oxide red)    | #944234 | 3.51:1   |
| Types, enums, regex                      | Rokushō (verdigris)         | #34635A | 3.52:1   |
| Properties                               | Slate                       | #465F67 | 3.50:1   |

**What was tried and set aside**

- **Dusk (half-desaturated cream, #C2B9A8).** Same brightness as Sumi but keeping half the warmth. It still read as yellow at night.
- **Hanshi (e-ink page, #C8C5BE).** A near-monochrome paper-and-ink look modeled on e-readers and manga pages. Calm, but with the pigments reduced to tints, code roles were too hard to tell apart.
- **Three dark grounds from traditional darks:** Keshizumi (消炭, soft charcoal #242220), Kon (紺, muted indigo #1D2130) and Kurotobi (黒鳶, smoky red-brown #2A221F), each with warm Kinari text at about 10.8:1. All readable, but a dimmed page fit the pitch better than switching to a dark theme.

The trade-off to accept: brightening the pigments on the gray page relaxes their contrast to ~3.5:1, trading the strict 4.5:1 floor for colors that read clearly in dim light.

## Ryū: the Kanagawa Dragon variant

Ryū is a second dark theme for people who already like Kanagawa Dragon. It keeps Dragon's grounds, chrome, diffs and diagnostics, but swaps in Soshoku's text and syntax colors, so the editor reads like Soshoku while the surrounding UI stays familiar.

**The inspiration: wisteria at night in Kyoto**

Ryū is inspired by wisteria at night in Kyoto. The ground is a dark, quiet garden after sunset. The warm pigments (keywords, functions, strings) glow like lanterns against it. The wisteria is the soft violet that stays in the background: property keys use Fujiiro 藤色 (`#9F94B8`), a muted lavender that sits behind the code instead of competing with it.

Property keys were gray (`#A8A29A`) at first and blended into the ground. A saturated sky blue (`#7FB4CA`) fixed the visibility but clashed with the warm ink. Wisteria gave keys a clear hue at a contrast of 6.35:1, which is lower than body text (13.8:1), so keys stay secondary.

**What comes from Kanagawa Dragon**

- Editor ground `#181616`, chrome `#12120f`, raised surfaces `#1d1c19`, active line `#c5c9c50d`, selection `#39383699`, search `#8ea4a233`, borders `#393836`.
- Diff and status backgrounds use the panel color `#1d1c19`.
- Git and diagnostics: add `#8a9a7b`, delete `#c4746e`, change `#c4b28a`, error `#e82424`, warning `#ff9e3b`, info `#8ba4b0`, hint `#8ea4a2`.

**What comes from Soshoku**

- Body text `#E6E1D6`, muted `#9A948C`, line numbers `#807870`, accent `#F66151`.
- Syntax: keywords `#E6C384` (Kanagawa carpYellow), tags `#FFA066` (Kanagawa surimiOrange), functions and links `#D98A5B` (copper), types `#5FC2AE` (teal), strings `#8FBF6A` (bamboo), numbers `#D9A24E` (ochre), constants `#F66151` (cherry), escapes `#D9A0A8` (pink), properties `#9F94B8` (Fujiiro, wisteria), operators `#B8BFCB`.

Every Soshoku text and syntax color clears 4.5:1 on Dragon's `#181616` ground, except `predictive` (4.15:1), which stays faint on purpose.

## How we got here

The palette came out of five steps, and each one traces back to a specific decision.

1. **Baseline.** Started from the Kanagawa Light (Lotus) terminal color scheme, converted into a Zed theme with a #F2ECBC background.
2. **Warmer and stronger.** Moved the ground to #EAE092, then raised overall contrast by darkening text, surfaces, borders and accents.
3. **New direction.** Set Kanagawa aside and rebuilt around the research palette: Soshoku ground, Sumi-iro ink, Usukō chrome, Bengara accent, with code colored in traditional pigments.
4. **Measured, not guessed.** Calculated contrast ratios for every text and syntax color, then darkened comments, muted text, ochre, slate and others until each cleared 4.5:1.
5. **Deeper ground.** Preferred #DFD3BA over the research's #E8DEC8, so chrome, selection and borders moved down with it and the reds, greens, teals and ash tones were deepened to hold contrast.
6. **A night page.** Tested the day theme with the lights off, then compared a warm and a gray dimmed page, an e-ink page and three traditional dark grounds side by side. The gray dimmed page won and became the second theme, Sumi. It was developed as "Dusk Gray" and renamed so the pair reads as paper (Washi) and ink (Sumi).

## What the research supports

The design logic holds up, but several claims in the research are overstated or unverified, so pitch the look and the measured contrast rather than health benefits. Both research rounds were AI search answers. I did not re-check them against outside sources: rows marked Measured were calculated from the hex values, and the rest rely on my background knowledge.

| Claim in the research                               | Status                                                                                                                                                                    | How to pitch it                                                                 |
| --------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------- |
| Warm tones cut blue light and reduce eye fatigue    | Overstated. Warm tones do lower brightness and the blue share of the light, but reviews of blue-light filtering have not found clear evidence that it reduces eye strain. | Say it is gentler and lower-glare, not that it prevents strain.                 |
| Lowers peak luminance by about 20% versus white     | Measured. #E8DEC8 is 26% below white in relative luminance and the final #DFD3BA is 34% below. Relative luminance is not the same as perceived brightness.                | Cite the 34% figure for the final ground.                                       |
| #2C2825 on #E8DEC8 gives 11.4:1 contrast            | Measured. The real figure is 10.93:1, and 9.85:1 on the final ground. Both clear the 7:1 AAA level.                                                                       | Quote 9.85:1.                                                                   |
| Pure black on white causes halation and fatigue     | Plausible and widely reported, but not tested here.                                                                                                                       | Frame it as a design choice, not a finding.                                     |
| Thin Mincho strokes look washed out in dark themes  | Forum reports quoted by the search answer. Not verified, and this palette is light.                                                                                       | Leave it out of the pitch.                                                      |
| Soshoku (素色) means raw unbleached parchment       | Unconfirmed. The term more commonly means a plain, undecorated color, so the "raw fiber" sense came from the search answer.                                               | Check a Japanese color reference before presenting it as established tradition. |
| Kuchinashi is a soft gardenia tint (#D8C39E)        | Adapted. The traditional gardenia dye color is a much stronger yellow, so #D8C39E is a muted reinterpretation.                                                            | Call it "inspired by" kuchinashi.                                               |
| Hex values for Kinari, Torinoko, Usukō and the rest | Screen approximations from the search answer. Traditional color hex values differ between sources.                                                                        | Present them as suggested screen values, not standards.                         |

What stands on solid ground: no pure white or pure black, a warm matte ground, measured contrast on every text color, and a palette whose names and hues come from real Japanese color traditions.

## Using it

Soshoku ships as one Zed theme file, soshoku.json, holding three themes: "Soshoku Washi" for daylight, "Soshoku Sumi" for dim rooms, and "Soshoku Ryū" for a dark room. Ports for VS Code, WezTerm and Neovim, and a live palette preview, live at https://github.com/ThomasQuan/Soshoku. Both cover the editor, panels, tabs, status bar, terminal colors, collaborator cursors and every syntax role in this document.

To try them, copy soshoku.json into \~/.config/zed/themes/, open the theme selector from the command palette and pick either one. Zed reloads theme files on save, so edits to the JSON show up live.

To switch automatically, map the pair to macOS appearance in Zed's settings. When the system turns dark in the evening, Zed moves to Sumi:

```json
"theme": {
  "mode": "system",
  "light": "Soshoku Washi",
  "dark": "Soshoku Ryū"
}
```

## Next steps

Six things would firm up the pitch before it goes in front of anyone.

- [ ] Confirm the Soshoku and Kuchinashi names against a Japanese color reference.
- [ ] Test the theme in direct daylight and in a dim room, and note any color that feels off.
- [ ] Check that the chrome (#D5C8AB) still separates clearly from the editor (#DFD3BA).
- [ ] Decide whether selections need to be stronger than #CDB682 on the editor ground.
- [ ] Sync the day theme JSON with this doc. The shipped file still uses the earlier values (editor #E8DEC8, Bengara #9E4737, comments #5F574D, strings #4C6A3A), and Sumi was derived from those.
- [ ] Check that Sumi's chrome (#B4B1AA) separates from its editor (#BDBAB3) in a dark room.
