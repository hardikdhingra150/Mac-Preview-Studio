# Mac App Store Submission Guide

This project contains the first native macOS prototype for MacPreview Studio. Public distribution cannot be completed by an assistant alone because Apple requires the account owner to sign in, accept agreements, provide tax/banking details, create certificates, answer privacy questions, and submit the app through App Store Connect.

## What You Need

- Apple Developer Program membership.
- Full Xcode installed from Apple.
- A bundle identifier, for example `com.yourname.macpreviewstudio`.
- App icon in all required macOS sizes.
- Screenshots for the Mac App Store listing.
- Privacy policy URL if you collect any user data.
- Export compliance answers.
- Your Apple Developer Team selected locally in Xcode.

## Prepared In This Repository

- Draft app metadata in this file.
- Draft privacy policy in `PRIVACY_POLICY.md`.
- Sandbox entitlement template in `Packaging/MacPreviewStudio.entitlements`.
- App bundle Info.plist template in `Packaging/MacPreviewStudio-Info.plist`.
- Local `.app` packaging helper in `scripts/package_app.sh`.

## Suggested Listing Draft

App name: MacPreview Studio

Subtitle: Preview, paint, write, erase, create.

Description:

MacPreview Studio is a modern macOS document preview and markup workspace. Open images and PDFs, draw with a pen or highlighter, erase strokes, add spellchecked text, create a blank canvas, rotate your work, export PNG snapshots, and save edited PDFs.

It adds creative tools Apple Preview does not make central: a paint-focused studio, native PDF annotations, redaction blocks, shapes, arrows, zoom controls, undo/redo, and a cleaner annotation workflow.

Planned professional tools include OCR, true PDF redaction, signatures, crop, PDF form filling, page organization, and editable markup files.

Keywords:

preview, pdf, image, markup, annotate, paint, draw, erase, editor, notes, spellcheck

Category:

Productivity or Graphics & Design

## Release Steps

1. Install full Xcode and select it with `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer`.
2. Open this package in Xcode.
3. Create a macOS App target that depends on the `MacPreviewPlus` source, or convert this package into a full Xcode project.
4. Set signing to your Apple Developer team.
5. Enable App Sandbox and file read/write user-selected file entitlements.
6. Archive the app with `Product > Archive`.
7. Validate and upload from Xcode Organizer.
8. Create the App Store Connect listing, upload screenshots, answer privacy/export questions, and submit for review.

## Honest Scope Note

“Everything” is a product vision, not a single safe first release. Apple Preview includes years of PDF, image, scanning, forms, print, accessibility, and system integration work. The right way to win is to ship a focused first version, then add advanced tools without breaking user files.
