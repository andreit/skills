# Tests: figma

## Should trigger

- "Implement this frame from https://www.figma.com/design/<key>/App?node-id=1-2 in our React app."
- "Pull the design tokens from this Figma file into our Tailwind config."
- "Export the icons on this Figma page as SVG."
- "Create a FigJam flowchart of our auth flow."
- "Add a Button component with variants to our Figma library."
- "Set up the Figma MCP server in OpenCode."
- "I'm out of Figma MCP calls, but I still need to read this file."
- "Map our React components to Figma with Code Connect."
- "Reply to the design-review comments on this Figma file."
- "Attach our Storybook link to this Figma component as a dev resource."
- "Delete my comment about the header on this Figma file." (should list comments for the ID, warn it is not undoable, dry-run first)
- "Edit this Figma canvas to rename the layers" while on a Starter plan, out of quota (should trigger and state the limit plainly, offering a comment instead).

## Should NOT trigger

- "Create a Sketch symbol for this button."
- "Export this Penpot board to SVG."
- "Build an Adobe XD prototype for the checkout flow."
- "Make a Framer landing page for our product."
- "Design a Canva poster for the launch event."
- "Write CSS for a card component." (no Figma source)
- "Draw a Mermaid sequence diagram of the login flow." (no FigJam target)
- "Add a project page to my Adobe Portfolio site."
- "Scaffold a Figma plugin that renames layers." (plugin development)
- "What's the CSS equivalent of Figma auto layout?" (conceptual, no file)
- "Export these artboards from Sketch." (near miss: Sketch, not Figma)
