<script lang="ts">
	// Placeholder mark: an inner-join Venn. Strokes use currentColor so the tile sets the colour.
	// The final mark is chunk 11's design pass.
	const id = $props.id();
</script>

<svg viewBox="0 0 64 64" aria-hidden="true">
	<defs>
		<clipPath id="{id}-a"><circle cx="25" cy="32" r="15" /></clipPath>
	</defs>
	<circle cx="39" cy="32" r="15" clip-path="url(#{id}-a)" fill="currentColor" opacity="0.55" />
	<circle cx="25" cy="32" r="15" fill="none" stroke="currentColor" stroke-width="4" />
	<circle cx="39" cy="32" r="15" fill="none" stroke="currentColor" stroke-width="4" />
</svg>
