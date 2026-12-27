# ReSpray for Trackmania Turbo

Choose a local car skin for each environment in **Garage Paintwork**. The saved choice follows that car into the official Solo Campaign and survives a restart.

[Download ReSpray Solo 0.3.0](https://github.com/ydooWoody/ReSpray/releases/tag/v0.3.0) | Windows | Openplanet for Turbo | One local player | Mouse | 16:9

## Install

1. Close Turbo and install Openplanet for Trackmania Turbo.
2. Download **ReSpray.op** from the release assets. Put one copy in `%USERPROFILE%\OpenplanetTurbo\Plugins`. Move any earlier copy, including `ReSpraySolo.op`, outside the Plugins folder before installing. The plugin appears as **ReSpray Solo Preview** in Openplanet.
3. Install at least one compatible car ZIP as described below, then start Turbo. **Restart after adding or replacing ZIPs.** Turbo indexes them at startup. Switch between indexed skins anytime in the Garage.

### Optional sample packs

Download **Orchid-0.3.0.zip** for a solid magenta finish or **ZStripe-0.3.0.zip** for striped bodywork and wheels. Each covers all four cars. Extract the **outer archive only** to a temporary folder. Copy its `Skins` folder into `Documents\TrackmaniaTurbo`, merging folders and preserving any existing files if names conflict. Keep each car ZIP inside its model folder intact. You can install one car or all four.

### Your own ZIPs

Use your Windows Documents folder, including its redirected location if applicable. Put trusted, Turbo-compatible ZIPs directly under `Documents\TrackmaniaTurbo\Skins\Models` in the matching folder. Create missing folders as needed.

| Environment | Example path under Models |
| --- | --- |
| Canyon | `CanyonCarCE\ZStripe.zip` |
| Valley | `ValleyCarCE\Orchid.zip` |
| Lagoon | `LagoonCarCE\ZStripe.zip` |
| Stadium | `StadiumCarCE\Orchid.zip` |

A single environment is enough. Use a short, unique filename. Names beginning with a dot and the name `Default` are reserved. A name in the list means ReSpray found a ZIP. Turbo still needs a compatible model and textures to render it.

## Choose a skin

1. Open **Garage & Mix > Garage Paintwork**. If the Openplanet toolbar is capturing input, press **F3** to close it.
2. **Preview Only** means the current paint cannot be used for a race override. Note your original design first. Choose **Legendary Paintworks > Try Hard** (the yellow smiley), then leave Garage Paintwork and reopen it. This changes Turbo's active paint. ReSpray cannot unlock a locked preset. If the picker already supports your original **Default**, leave it selected.
3. Use the car arrows and check the environment name in the upper right. Choose **Browse Skins** and click a name to preview it. **Back** cancels the preview. Matching filenames may also affect background cars during preview.
4. Click **Apply to Solo**. Look for a **star**, **Saved / Start Solo Campaign** and the name beside **Solo Race**. The Garage shows your native paint again when preview ends. A starred choice is already saved.
5. Leave the Garage. Open **Campaign > Solo Campaign**, confirm **Solo Campaign**, then choose a series and track thumbnail for the saved environment. The skin appears on your race car. Repeat for other environments in any order.

## Troubleshooting and removal

- **No local skins or Missing** - Check the active car, folder and ZIP nesting, then restart Turbo.
- **Paused / Reapply** - A change of native paint can pause a saved choice. Reopen Garage on a supported preset and apply again.
- **Native paint in the race** - Check that the correct environment is starred, the ZIP is compatible and the native preset matches the one used when saving. Start through the numbered Solo Campaign grid.
- **Restore** - Open **Browse Skins** and click **Clear** (or **Default** on the Default base) for each car you want to reset. If you switched to Try Hard, reselect your previous design in Turbo's own Paintworks menu. Leave and reopen Garage to refresh.
- **Uninstall** - Clear the choices, leave Garage, close Turbo normally and remove `ReSpray.op`. You can remove the sample ZIPs independently.

ReSpray saves choices in Openplanet settings. Saving can also commit pending Openplanet settings. It temporarily sets the native skin name during loading and restores the previous value after spawn or cancellation. If Turbo closes mid-load, check Garage before continuing. The plugin does not edit `Profile.Gbx`, change unlocks or download skins.

## Scope and credits

Verified on Turbo at 1600 x 900 with Try Hard. The saved choices survived restart and rendered in Solo Campaign on Canyon #01, Valley #11, Lagoon #21 and Stadium #32. Controller-only navigation, Next Track, other modes, modified menu layouts and account switching are outside the tested scope.

Orchid and ZStripe are community designs based on the `white_grey_black` variant of the [Trackmania Turbo 20th Anniversary skin pack](https://drive.google.com/drive/folders/14XeE9XQuW9yF5SUTxiyVWDdk_8uHkVu7), used with permission. Each optional archive contains its own credits. No affiliation or endorsement is implied.

The five files in `src/` are the exact contents of `ReSpray.op`. To build a local copy, ZIP the files directly at the archive root and change the extension to `.op`. Archive timestamps and compression can change the hash. See [SHA256SUMS.txt](SHA256SUMS.txt) to check downloaded release assets.
