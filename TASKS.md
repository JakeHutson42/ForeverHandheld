# WoW: Forever handheld add-on

## First build

- [x] Save the visual direction and approved style matrix in the [UI guide](UI-GUIDE.md).
- [x] Add the Lua and manifest for setup, the native layout, the settings drawer, and the first visual options.
- [ ] Verify the first build on a Deck in the live Forever client, including scale changes on an already active layout, restoring the previous layout, and returning to play after closing the drawer.

## Action bars

- [ ] **Classic.** Offer a WoW: Forever-style bar with an embedded menu that opens the native game panels. Keep the menu usable with the Deck controls and verify that closing a panel returns focus to gameplay.
- [ ] **Ornate.** Keep the sculpted four-group layout from the approved direction. Reduce its overall height, including the rails, group headers, and bookends, for a lower profile at 1280 × 800.
- [ ] **Compact Rectangular.** Offer a substantially shorter bar with rectangular groups. Keep all four groups in the current set visible and in stable positions. Give the active group a clear perimeter and brighter label while keeping the other groups readable.
- [ ] Put the layout selector and **Show Gryphons** in **Settings → Action Bars**. Use Forever’s built-in gryphon artwork at its original proportions where the live client supports it. Size the bookends to sit low beside the bar. Hiding the decoration should leave the slots and their anchors in place.
- [ ] Use WoW’s native action bindings, glyphs, slot contents, trigger groups, highlights, and set paging for every layout. Test Base, LT, RT, and LT + RT, including returning to Base on release. Verify a 30-plus-action loadout across multiple native sets. Each set has 28 assignable actions, with 84 across the three sets.
- [ ] Keep Blizzard’s active-group-only display available as a separate choice where supported. Compact Rectangular is a layout with all four groups visible.
- [ ] Test an optional Steam Input rear-grip shortcut for the drawer or mode toggle. Confirm it works alongside the stock Deck control layout and native WoW targeting and interactions.

## Gameplay and settings

- [ ] Offer first-run preview, apply, and restore for the Deck layout. Verify the previous layout can be restored and the handheld layout works after relogging.
- [ ] Build Questing and Gathering from the same HUD anchors. Put the player portrait, health, and resource at upper left, party below, and the target beside the player when relevant. Put the enemy cast under the target and the player cast above the action bar. Anchor chat at lower left and the quest list directly below the upper-right minimap.
- [ ] Give Gathering a larger minimap and a lighter utility area. Test an unexpected pull, immediate native combat input, and automatic return to Gathering after combat ends. Leave Skilling for a later release.
- [ ] Use a left drawer with vertically scrollable categories and clear controller focus. Test opening native panels, switching categories, and returning focus to play.
- [ ] Offer HUD Scale, Text Size, Minimap Size, and Square or Round map shape. Verify on the Deck at 1280 × 800 with a full party, both cast bars, and a long tracked objective. Keep the central world view clear as scale increases.

## Visual checks

- [ ] Apply detailed engraved silver and aged-bronze accents to outer frames and corners. Keep individual slots, bar tracks, and other dense controls slim.
- [ ] Use charcoal for gameplay surfaces and warm, low-texture parchment for open menu content. Use ivory on dark surfaces and near-black ink on parchment. Show controller focus with a complete outline and keep noninteractive surfaces still.
