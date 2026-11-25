# Wishlist brandxn

Lists of items to buy, with the product photo saved on the server, totals per list and a purchased state.
One Node process with a SQLite file, no database container.

## Notes

- The image is built on deploy from the upstream source pinned to one commit.
  - `code/web/ui.patch` changes the web app and, for virtual lists, the server too (the name is historical).
    - Looks: a free emoji input, more icons and a wider layout that aligns the header and buttons with the content.
    - Lists: a "Sort By" menu (manual, name A-Z, name Z-A) kept in the user settings, also applied to the list pickers, and natural number ordering (8TB before 12TB) for names and lists.
    - Action sheets with many options (like "Move to list") are capped at 90% of the screen height, scroll, and left-align long names with an ellipsis.
    - Tags can get a manual colour from the tag menu, saved in the user settings (`tagColors`).
    - Consumable items: a "Consumable" switch in Edit Details gives the item a red border, keeps it in the open list and in Purchased, and a "Buy again" button counts each purchase (`consumables` in the user settings). Totals use the count.
    - Virtual lists: groupings of items picked by hand, marked with a "Virtual" badge. The items stay in their real lists, so marking one as purchased changes the real item. They live in the database tables `virtual_lists` and `virtual_list_items`, so the backup includes them.
    - The notes box is taller and deleting a list from inside it no longer leaves a black screen.
  - To update, change `COMMIT` in `code/web/dockerfile` and check the patch still applies.
- `WISHLIST_BRANDXN_WEB_LOCALE` in the host `.env` sets the money format for everyone, such as `en-US`.
  - Empty follows each browser's language. A change needs a rebuild.
- The first account to register becomes the admin, later sign-ups are closed.
  - Usernames are 2 to 32 letters, numbers, dots, dashes or underscores.
- `/data` holds the database and the downloaded images.
