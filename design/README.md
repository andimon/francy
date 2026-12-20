# Design

`francy.penpot` is the Francy UI kit as a [Penpot](https://penpot.app) file: every shared component in the light and dark themes (**Components**), and the colours, type, icons, spacing and radius (**Foundations**). The colours and type are also saved as library colours and typographies. To open it: in Penpot, **Projects › Import**.

## The kit

`francy.mjs` is what the file is drawn with, and what each app's own design script uses, so the apps' screens are made of the same parts as their pages:

```js
import * as penpot from "@penpot/library";
import { createKit } from "../deps/francy/design/francy.mjs";

const kit = createKit(penpot, { iconsDir: "../deps/heroicons/optimized/24/outline" });
kit.ctx.addFile({ name: "My app" });
kit.addLibrary();
kit.ctx.addPage({ name: "Screens" });
kit.board("Home / mobile", 0, 0, 390, 800, () => {
  kit.navbar(0, 0, 390, { mobile: true, name: "My app", links: ["Home"] });
  kit.button(16, 96, 358, "Save");
});
kit.ctx.closePage();
await kit.write("my_app.penpot");
```

Each drawing function matches a component in `lib/francy`, with the colours of `assets/css/francy.css`. When either changes, change the other.

## Rebuilding

```sh
mix deps.get            # the Heroicons the kit draws
cd design
npm install
npm run build           # writes francy.penpot
```
