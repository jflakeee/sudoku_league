// @ts-check
const { test, expect } = require('@playwright/test');
const { resetApp } = require('./helpers');

/**
 * Helper: create a 9x9 puzzle grid (deterministic, all given).
 */
function makePuzzle9x9() {
    return `Array.from({ length: 9 }, (_, r) =>
        Array.from({ length: 9 }, (_, c) => ((r * 3 + Math.floor(r / 3) + c) % 9 + 1))
    )`;
}

/**
 * Helper: navigate print flow (mode-select → difficulty → print) with a variant.
 */
async function printWithVariant(page, variant, boardSize = 9) {
    await page.click('[data-action="print-new"]');
    await page.waitForSelector('#screen-mode-select.active');

    // Select board size if not 9
    if (boardSize !== 9) {
        await page.click(`.size-option[data-size="${boardSize}"]`);
    }

    // Select variant
    if (variant !== 'standard') {
        await page.click(`.variant-option[data-variant="${variant}"]`);
    }

    await page.click('[data-action="select-mode"]');
    await page.waitForSelector('#difficulty-modal', { state: 'visible' });
    await page.click('.difficulty-option[data-difficulty="easy"]');
    await page.waitForSelector('#screen-print.active', { timeout: 15000 });
}

test.describe('Print Screen – Variant Support', () => {
    test.beforeEach(async ({ page }) => {
        await resetApp(page);
    });

    // -----------------------------------------------------------------------
    // 1. Variant section visible in print mode
    // -----------------------------------------------------------------------

    test('variant section is visible in print mode', async ({ page }) => {
        await page.click('[data-action="print-new"]');
        await page.waitForSelector('#screen-mode-select.active');

        const variantSection = page.locator('.variant-section');
        await expect(variantSection).toBeVisible();
    });

    test('game mode section is hidden in print mode', async ({ page }) => {
        await page.click('[data-action="print-new"]');
        await page.waitForSelector('#screen-mode-select.active');

        const gameModeSection = page.locator('.game-mode-options').locator('..');
        await expect(gameModeSection).toBeHidden();
    });

    // -----------------------------------------------------------------------
    // 2. Board size restriction for 9x9-only variants
    // -----------------------------------------------------------------------

    test('9x9-only variant disables non-9x9 size buttons', async ({ page }) => {
        await page.click('[data-action="print-new"]');
        await page.waitForSelector('#screen-mode-select.active');

        // Select a 9x9-only variant (even-odd is in NINE_ONLY_VARIANTS)
        await page.click('.variant-option[data-variant="even-odd"]');

        // 4x4 button should be disabled
        const btn4 = page.locator('.size-option[data-size="4"]');
        await expect(btn4).toHaveClass(/disabled/);

        // 9x9 button should still be active
        const btn9 = page.locator('.size-option[data-size="9"]');
        await expect(btn9).toHaveClass(/active/);
    });

    // -----------------------------------------------------------------------
    // 3. Diagonal variant print rendering
    // -----------------------------------------------------------------------

    test('diagonal variant renders diagonal cells', async ({ page }) => {
        await printWithVariant(page, 'diagonal');

        // Diagonal cells should have the .diagonal class
        const diagonalCells = page.locator('.print-cell.diagonal');
        const count = await diagonalCells.count();
        // 9x9: main diagonal (9) + anti-diagonal (9) - center overlap (1) = 17
        expect(count).toBe(17);
    });

    test('diagonal variant header shows variant label', async ({ page }) => {
        await printWithVariant(page, 'diagonal');

        await expect(page.locator('.print-grid-header')).toContainText('대각선');
    });

    // -----------------------------------------------------------------------
    // 4. Windoku variant print rendering
    // -----------------------------------------------------------------------

    test('windoku variant renders windoku-window cells', async ({ page }) => {
        await printWithVariant(page, 'windoku');

        const windowCells = page.locator('.print-cell.windoku-window');
        const count = await windowCells.count();
        // 4 windows × 9 cells = 36
        expect(count).toBe(36);
    });

    test('windoku variant header shows variant label', async ({ page }) => {
        await printWithVariant(page, 'windoku');

        await expect(page.locator('.print-grid-header')).toContainText('윈도쿠');
    });

    // -----------------------------------------------------------------------
    // 5. Even-odd variant print rendering
    // -----------------------------------------------------------------------

    test('even-odd variant renders cell markers', async ({ page }) => {
        await printWithVariant(page, 'even-odd');

        // Even-odd entries should have evenOddMap → cells with cell-even or cell-odd
        const evenCells = page.locator('.print-cell.cell-even');
        const oddCells = page.locator('.print-cell.cell-odd');
        const totalMarkers = await evenCells.count() + await oddCells.count();
        // Should have at least some markers
        expect(totalMarkers).toBeGreaterThan(0);
    });

    test('even-odd variant header shows variant label', async ({ page }) => {
        await printWithVariant(page, 'even-odd');

        await expect(page.locator('.print-grid-header')).toContainText('짝홀');
    });

    // -----------------------------------------------------------------------
    // 6. Killer variant print rendering
    // -----------------------------------------------------------------------

    test('killer variant renders cage borders', async ({ page }) => {
        await printWithVariant(page, 'killer');

        // Killer cages should produce cage-border-* classes
        const cageBorderCells = page.locator('.print-cell[class*="cage-border"]');
        const count = await cageBorderCells.count();
        expect(count).toBeGreaterThan(0);
    });

    test('killer variant renders cage sum labels', async ({ page }) => {
        await printWithVariant(page, 'killer');

        const sumLabels = page.locator('.print-cage-sum');
        const count = await sumLabels.count();
        expect(count).toBeGreaterThan(0);
    });

    test('killer variant header shows variant label', async ({ page }) => {
        await printWithVariant(page, 'killer');

        await expect(page.locator('.print-grid-header')).toContainText('킬러');
    });

    // -----------------------------------------------------------------------
    // 7. Anti-knight / anti-king (no visual markers, header only)
    // -----------------------------------------------------------------------

    test('anti-knight variant header shows variant label', async ({ page }) => {
        await printWithVariant(page, 'anti-knight');

        await expect(page.locator('.print-grid-header')).toContainText('안티나이트');
    });

    test('anti-king variant header shows variant label', async ({ page }) => {
        await printWithVariant(page, 'anti-king');

        await expect(page.locator('.print-grid-header')).toContainText('안티킹');
    });

    // -----------------------------------------------------------------------
    // 8. Standard variant (no extra visual elements)
    // -----------------------------------------------------------------------

    test('standard variant header does not show variant label', async ({ page }) => {
        await printWithVariant(page, 'standard');

        const headerText = await page.locator('.print-grid-header').textContent();
        // Should not contain any variant label (except the difficulty + size)
        expect(headerText).not.toContain('대각선');
        expect(headerText).not.toContain('킬러');
        expect(headerText).not.toContain('윈도쿠');
    });

    // -----------------------------------------------------------------------
    // 9. Full print flow test (mode-select → difficulty → print)
    // -----------------------------------------------------------------------

    test('full print flow generates puzzle and shows grid', async ({ page }) => {
        await printWithVariant(page, 'diagonal');

        // Grid should be rendered
        await expect(page.locator('.print-grid')).toBeVisible();
        // Should have 81 cells (9x9)
        const cellCount = await page.locator('.print-cell').count();
        expect(cellCount).toBe(81);
    });

    // -----------------------------------------------------------------------
    // 10. History-based print preserves variant from entry data
    // -----------------------------------------------------------------------

    test('history-based print shows diagonal cells from entry data', async ({ page }) => {
        // Seed history with a diagonal variant entry
        await page.evaluate(() => {
            const entries = [{
                id: 'print-diag-test',
                date: new Date().toISOString(),
                difficulty: 'easy',
                mode: 'classic',
                boardSize: 9,
                variant: 'diagonal',
                score: 100,
                time: 60,
                mistakes: 0,
                puzzle: Array.from({ length: 9 }, (_, r) =>
                    Array.from({ length: 9 }, (_, c) => ((r * 3 + Math.floor(r / 3) + c) % 9 + 1))
                ),
                solution: Array.from({ length: 9 }, (_, r) =>
                    Array.from({ length: 9 }, (_, c) => ((r * 3 + Math.floor(r / 3) + c) % 9 + 1))
                ),
                given: Array.from({ length: 9 }, () => Array(9).fill(true)),
            }];
            localStorage.setItem('sudoku_gameHistory', JSON.stringify(entries));
        });

        await page.click('[data-navigate="history"]');
        await page.waitForSelector('#screen-history.active');
        await page.click('.btn-print-single');
        await page.waitForSelector('#screen-print.active');

        // Diagonal cells should be rendered
        const diagonalCells = page.locator('.print-cell.diagonal');
        const count = await diagonalCells.count();
        expect(count).toBe(17);

        // Header should show variant label
        await expect(page.locator('.print-grid-header')).toContainText('대각선');
    });

    // -----------------------------------------------------------------------
    // 11. Print count with variant
    // -----------------------------------------------------------------------

    test('print count section visible in print mode', async ({ page }) => {
        await page.click('[data-action="print-new"]');
        await page.waitForSelector('#screen-mode-select.active');

        const printCountSection = page.locator('.print-count-section');
        await expect(printCountSection).toBeVisible();
    });
});
