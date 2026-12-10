/**
 * Take the "Additional CSS class(es)" field out of the sidebar, for a client.
 *
 * WHAT THIS REPLACES, AND WHY IT HAD TO. The panel used to do this by switching the
 * `customClassName` support off for anyone without `edit_theme_options`. That is not a way
 * of hiding a field: core only declares the `className` attribute while the support is on,
 * and only writes it into saved markup on the same condition. So for an Editor the class
 * simply stopped existing — the markup their editor regenerated no longer matched the
 * markup in the database, and every block carrying a class came up as "Block contains
 * unexpected or invalid content". On the port where this was found, 404 blocks across 196
 * pattern files carried one. See the long note in `dimensions.js`.
 *
 * SO THE SUPPORT STAYS ON AND ONLY THE CONTROL GOES. A hidden control cannot take an
 * attribute down with it: the worst this file can do is fail to hide something.
 *
 * WHY NOT PLAIN CSS. The field's own wrapper carries only generated class names —
 * `bdd-b--ad-adcafa-2jxl4k ej5x27r4` on the day this was written — which change between
 * builds. The panel around it is stable (`block-editor-block-inspector__advanced`) but it
 * also holds HTML anchor, and anchors are what a design's jump links are built on, so
 * hiding the panel would cost the client something real. The label is the only durable
 * handle, and it is matched in the editor's own language rather than in English, because
 * core translates it.
 *
 * IF A WORDPRESS RELEASE CHANGES THAT LABEL the field simply comes back — the harmless way
 * for this to fail, and it belongs in the handover note rather than being left as a silent
 * dependency on a core string.
 *
 * @package theme-textdomain
 */

( function () {
	'use strict';

	var SETTINGS = window.xxpHideClassField || {};
	var LABEL = String( SETTINGS.label || '' ).trim();

	if ( ! LABEL ) {
		return;
	}

	/**
	 * Hide the one control whose label is that string, wherever the inspector has drawn it.
	 *
	 * @return void
	 */
	function hide() {
		var panels = document.querySelectorAll( '.block-editor-block-inspector__advanced' );

		Array.prototype.forEach.call( panels, function ( panel ) {
			var labels = panel.querySelectorAll( 'label, .components-base-control__label' );

			Array.prototype.forEach.call( labels, function ( label ) {
				if ( LABEL !== ( label.textContent || '' ).trim() ) {
					return;
				}

				var control = label.closest( '.components-base-control' ) || label.parentElement;

				if ( control && 'none' !== control.style.display ) {
					control.style.display = 'none';
				}
			} );
		} );
	}

	/*
	 * The inspector is rebuilt whenever the selection changes, so one pass at load would
	 * hide the field for the first block and no other. The observer is kept on the sidebar
	 * rather than on the document, and it only reads — no layout is measured, so it cannot
	 * become the reason typing feels slow on a page of four hundred blocks.
	 */
	function watch() {
		var root = document.querySelector( '.interface-interface-skeleton__sidebar' ) || document.body;

		hide();

		new window.MutationObserver( hide ).observe( root, { childList: true, subtree: true } );
	}

	if ( 'loading' === document.readyState ) {
		document.addEventListener( 'DOMContentLoaded', watch );
	} else {
		watch();
	}
}() );
