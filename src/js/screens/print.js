/**
 * Print Screen Controller
 *
 * Renders puzzle grids for printing (single, dual, quad, six, eight layout on A4).
 *
 * @module screens/print
 */

import { getBlockSize } from '../core/board-config.js';
import { exportAsPng, exportAsSvg } from '../utils/export.js';
import { DIFFICULTY_LABELS, VARIANT_LABELS } from '../utils/constants.js';
import { getCSSClass } from '../core/variant-rules.js';

// ---------------------------------------------------------------------------
// Constants
// ---------------------------------------------------------------------------


const LAYOUT_LIMITS = {
    single: 1,
    dual: 2,
    quad: 4,
    six: 6,
    eight: 8,
};

// ---------------------------------------------------------------------------
// Module state
// ---------------------------------------------------------------------------

/** @type {object|null} */
let _app = null;

/** @type {string} Current layout key. */
let _layout = 'single';

/** @type {object[]} Entries to print. */
let _entries = [];

/** @type {boolean} Whether to show answer key (full solution). */
let _showAnswerKey = false;

// ---------------------------------------------------------------------------
// Grid rendering
// ---------------------------------------------------------------------------

/**
 * Create a printable grid table from a puzzle entry.
 *
 * @param {object} entry - History entry with puzzle, boardSize, difficulty.
 * @returns {HTMLElement}
 */
function createPrintGrid(entry) {
    const size = entry.boardSize || 9;
    const block = getBlockSize(size);
    const source = _showAnswerKey && entry.solution ? entry.solution : entry.puzzle;
    const wrapper = document.createElement('div');
    wrapper.className = 'print-grid-wrapper';

    // Header
    const header = document.createElement('div');
    header.className = 'print-grid-header';
    const diffLabel = DIFFICULTY_LABELS[entry.difficulty] || entry.difficulty;
    const variant = entry.variant || 'standard';
    const variantSuffix = variant !== 'standard' ? ` · ${VARIANT_LABELS[variant] || variant}` : '';
    header.textContent = `${diffLabel} · ${size}×${size}${variantSuffix}${_showAnswerKey ? ' (정답)' : ''}`;
    wrapper.appendChild(header);

    // Table
    const table = document.createElement('table');
    table.className = 'print-grid';
    table.dataset.size = String(size);

    for (let r = 0; r < size; r++) {
        const tr = document.createElement('tr');

        for (let c = 0; c < size; c++) {
            const td = document.createElement('td');
            td.className = 'print-cell';

            // Block borders
            if (c > 0 && c % block.cols === 0) {
                td.classList.add('block-left');
            }
            if (r > 0 && r % block.rows === 0) {
                td.classList.add('block-top');
            }

            // Variant CSS classes (diagonal, windoku-window)
            const variantClass = getCSSClass(variant, r, c, size);
            if (variantClass) td.classList.add(variantClass);

            // Even-odd markers
            if (variant === 'even-odd' && entry.evenOddMap && entry.evenOddMap[r]?.[c]) {
                td.classList.add(entry.evenOddMap[r][c] === 'even' ? 'cell-even' : 'cell-odd');
            }

            const val = source[r]?.[c] || 0;
            const isOriginalGiven = (entry.puzzle[r]?.[c] || 0) > 0;
            if (val > 0) {
                td.textContent = String(val);
                if (isOriginalGiven) td.classList.add('given');
            } else {
                td.innerHTML = '&nbsp;';
            }

            tr.appendChild(td);
        }

        table.appendChild(tr);
    }

    // Killer cage borders & sum labels
    if (variant === 'killer' && entry.cages) {
        const cells = table.querySelectorAll('tr');
        for (const cage of entry.cages) {
            const cageSet = new Set(cage.cells.map(c => `${c.row},${c.col}`));
            for (const { row: cr, col: cc } of cage.cells) {
                const td = cells[cr]?.children[cc];
                if (!td) continue;
                // Borders: add dashed border on edges adjacent to non-cage cells
                if (!cageSet.has(`${cr - 1},${cc}`)) td.classList.add('cage-border-top');
                if (!cageSet.has(`${cr + 1},${cc}`)) td.classList.add('cage-border-bottom');
                if (!cageSet.has(`${cr},${cc - 1}`)) td.classList.add('cage-border-left');
                if (!cageSet.has(`${cr},${cc + 1}`)) td.classList.add('cage-border-right');
            }
            // Sum label on the top-left cell of the cage
            const topLeft = cage.cells.reduce((a, b) =>
                a.row < b.row || (a.row === b.row && a.col < b.col) ? a : b
            );
            const sumTd = cells[topLeft.row]?.children[topLeft.col];
            if (sumTd) {
                const span = document.createElement('span');
                span.className = 'print-cage-sum';
                span.textContent = String(cage.sum);
                sumTd.style.position = 'relative';
                sumTd.appendChild(span);
            }
        }
    }

    // Wrap table in a container div for reliable aspect-ratio
    const container = document.createElement('div');
    container.className = 'print-grid-container';
    container.appendChild(table);
    wrapper.appendChild(container);
    return wrapper;
}

/**
 * Render the print preview area.
 */
function renderPreview() {
    const preview = document.getElementById('print-preview');
    if (!preview) return;

    preview.innerHTML = '';
    preview.className = `print-preview layout-${_layout}`;

    if (_entries.length === 0) {
        preview.innerHTML = '<div class="history-empty">인쇄할 퍼즐이 없습니다.</div>';
        return;
    }

    const limit = LAYOUT_LIMITS[_layout] || 1;
    const entriesToRender = _entries.slice(0, limit);

    entriesToRender.forEach(entry => {
        if (entry.puzzle) {
            preview.appendChild(createPrintGrid(entry));
        }
    });
}

// ---------------------------------------------------------------------------
// Public API
// ---------------------------------------------------------------------------

/**
 * Initialise the print screen.
 *
 * @param {object} app - Application context.
 */
export function initPrintScreen(app) {
    _app = app;

    const printScreen = document.getElementById('screen-print');
    const answerCheckbox = document.getElementById('print-answer-key');

    if (printScreen) {
        // Layout toggle buttons
        printScreen.addEventListener('click', (e) => {
            const layoutBtn = e.target.closest('.print-layout-btn');
            if (layoutBtn && layoutBtn.dataset.layout) {
                _layout = layoutBtn.dataset.layout;
                printScreen.querySelectorAll('.print-layout-btn').forEach(btn => {
                    btn.classList.toggle('active', btn.dataset.layout === _layout);
                });
                renderPreview();
                return;
            }

            const pngBtn = e.target.closest('[data-action="save-png"]');
            if (pngBtn) {
                const limit = LAYOUT_LIMITS[_layout] || 1;
                exportAsPng(_entries.slice(0, limit), _layout, _showAnswerKey);
                return;
            }

            const svgBtn = e.target.closest('[data-action="save-svg"]');
            if (svgBtn) {
                const limit = LAYOUT_LIMITS[_layout] || 1;
                exportAsSvg(_entries.slice(0, limit), _layout, _showAnswerKey);
                return;
            }

            const printBtn = e.target.closest('[data-action="do-print"]');
            if (printBtn) {
                window.print();
            }
        });
    }

    // Answer key checkbox
    if (answerCheckbox) {
        answerCheckbox.addEventListener('change', () => {
            _showAnswerKey = answerCheckbox.checked;
            renderPreview();
        });
    }

    // Screen show listener
    document.addEventListener('screen-show', (e) => {
        const detail = /** @type {CustomEvent} */ (e).detail;
        if (detail.screen === 'print') {
            _entries = detail.params?.entries || [];
            _showAnswerKey = false;
            if (answerCheckbox) answerCheckbox.checked = false;

            // Auto-select layout based on entry count
            const count = _entries.length;
            if (count >= 8) _layout = 'eight';
            else if (count >= 6) _layout = 'six';
            else if (count >= 4) _layout = 'quad';
            else if (count >= 2) _layout = 'dual';
            else _layout = 'single';

            if (printScreen) {
                printScreen.querySelectorAll('.print-layout-btn').forEach(btn => {
                    btn.classList.toggle('active', btn.dataset.layout === _layout);
                });
            }
            renderPreview();
        }
    });
}
