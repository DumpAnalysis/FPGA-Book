# Base-board locator sources

All views are from the component side, with the USB connector on the left. The locators simplify outlines and omit unrelated parts.

- iCEstick: Figure 1 of Lattice EB82 revision 1.1 shows the silkscreen with D1 above the center, D2 to the right, D3 below, D4 to the left and D5 at the center. [User guide](https://www.latticesemi.com/view_document?document_id=50701).
- Cu V2: the sheet-1 LED circuit connects logical LED0 through LED7 to components LED2 through LED9. [Schematic](https://cdn.alchitry.com/docs/Cu-V2/CuSchematic.pdf), [assembly model](https://cdn.alchitry.com/docs/Cu-V2/Cu.step).
- Au V2: the corresponding schematic and assembly model give the same physical order and button location. [Schematic](https://cdn.alchitry.com/docs/Au-V2/AuSchematic.pdf), [assembly model](https://cdn.alchitry.com/docs/Au-V2/Au.step).

In each vendor STEP assembly the component origins for LED2 through LED9 have x = 52.5 mm and y = 33.5, 31.5, 29.5, 27.5, 25.5, 23.5, 21.5 and 19.5 mm. S1 has x = 51.5 mm and y = 12.5 mm. The USB-C connector has x = 8.1 mm and y = 34.85 mm. The logical LED0 is therefore the farthest from the reset button and LED7 the nearest. The USB-side orientation agrees with the top views at the two product pages. These are document and geometry checks. Use the physical exercises to confirm the unit on the bench.

For the iCEstick bench record on both native Windows and WSL2, photograph the component side with USB left. Check the predicted D1 position above D5 and D2 to the right of D5, then record which LED blinks and which stays lit after a cold start.
