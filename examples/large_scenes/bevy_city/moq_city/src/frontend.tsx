/**
 * This file is the entry point for the React app, it sets up the root
 * element and renders the App component to the DOM.
 *
 * It is included in `src/index.html`.
 */

import "./moq_city.ts";
import * as Moq from "@moq/net";

// Must match bevy_city's --relay, including the /anon path.
const url = process.env.BUN_PUBLIC_RELAY_URL || "http://localhost:4443/anon";

const city = document.querySelector("moq-city");
if (city) city.url = url;

const about = document.getElementById("about");
if (city && about) {
        const effect = new Moq.Signals.Effect();
        effect.run((inner) => {
                about.hidden = inner.get(city.expanded) !== undefined;
        });
}
