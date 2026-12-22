Title: [PF-P2-MENU-123] Width test skips height and tap target

Low · MENU

### Description

The new food_photo_field_test.dart checks the photo button width (160) and no overflow, but not its height. A button that shrinks below 48dp or grows too tall at 2.0x text would still pass.

### Expected behavior

* The test asserts the button height is at least 48 at text scale 1.0 and 2.0.

### Actual behavior

* Only width and overflow are asserted.

### Potential Impact

* A future change could break the tap target unnoticed.

### Suggested Action Items

- [ ] `Backend`: None
- [ ] `Frontend`: Add a height assertion; optionally a store form width check.

### Screenshots

None: not visible in the UI.

### References

- Report items: [PF-P2-MENU-123](PF-P2-MENU-123.md)
- Found in: audit 2026-12-22, test review
