# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: game.spec.js >> Game Movement Tests >> should have game exposed on window.__game
- Location: tests/game.spec.js:14:3

# Error details

```
Test timeout of 30000ms exceeded while running "beforeEach" hook.
```

```
Error: page.waitForSelector: Test timeout of 30000ms exceeded.
Call log:
  - waiting for locator('#start-screen') to be hidden
    63 × locator resolved to visible <div id="start-screen">…</div>

```

# Page snapshot

```yaml
- generic [ref=e1]:
  - generic:
    - paragraph: WASD - Move | Shift - Sprint | Mouse - Look
    - paragraph: Click to start
  - generic [ref=e4]:
    - heading "3D Survival Game" [level=1] [ref=e5]
    - paragraph [ref=e6]: Explore the indoor map
    - button "Click to Start" [active] [ref=e7] [cursor=pointer]
```

# Test source

```ts
  1   | import { test, expect } from '@playwright/test';
  2   | 
  3   | test.describe('Game Movement Tests', () => {
  4   |   test.beforeEach(async ({ page }) => {
  5   |     await page.goto('http://localhost:5173');
  6   |     // Wait for game to load
  7   |     await page.waitForSelector('#game-container');
  8   |     // Click start button
  9   |     await page.click('#start-btn');
  10  |     // Wait for start screen to hide
> 11  |     await page.waitForSelector('#start-screen', { state: 'hidden' });
      |                ^ Error: page.waitForSelector: Test timeout of 30000ms exceeded.
  12  |   });
  13  |   
  14  |   test('should have game exposed on window.__game', async ({ page }) => {
  15  |     const hasGame = await page.evaluate(() => {
  16  |       return typeof window.__game !== 'undefined';
  17  |     });
  18  |     expect(hasGame).toBe(true);
  19  |   });
  20  |   
  21  |   test('should have player position', async ({ page }) => {
  22  |     const position = await page.evaluate(() => {
  23  |       return window.__game.player.position;
  24  |     });
  25  |     expect(position).toBeDefined();
  26  |     expect(position.x).toBeCloseTo(-10);
  27  |     expect(position.y).toBeCloseTo(2);
  28  |     expect(position.z).toBeCloseTo(-10);
  29  |   });
  30  |   
  31  |   test('should move forward when W is pressed', async ({ page }) => {
  32  |     const initialZ = await page.evaluate(() => {
  33  |       return window.__game.player.position.z;
  34  |     });
  35  |     
  36  |     // Press W key
  37  |     await page.keyboard.down('KeyW');
  38  |     await page.waitForTimeout(100);
  39  |     await page.keyboard.up('KeyW');
  40  |     
  41  |     // Wait for physics update
  42  |     await page.waitForTimeout(100);
  43  |     
  44  |     const finalZ = await page.evaluate(() => {
  45  |       return window.__game.player.position.z;
  46  |     });
  47  |     
  48  |     // Should have moved forward (z should decrease)
  49  |     expect(finalZ).toBeLessThan(initialZ);
  50  |   });
  51  |   
  52  |   test('should move backward when S is pressed', async ({ page }) => {
  53  |     const initialZ = await page.evaluate(() => {
  54  |       return window.__game.player.position.z;
  55  |     });
  56  |     
  57  |     // Press S key
  58  |     await page.keyboard.down('KeyS');
  59  |     await page.waitForTimeout(100);
  60  |     await page.keyboard.up('KeyS');
  61  |     
  62  |     // Wait for physics update
  63  |     await page.waitForTimeout(100);
  64  |     
  65  |     const finalZ = await page.evaluate(() => {
  66  |       return window.__game.player.position.z;
  67  |     });
  68  |     
  69  |     // Should have moved backward (z should increase)
  70  |     expect(finalZ).toBeGreaterThan(initialZ);
  71  |   });
  72  |   
  73  |   test('should move left when A is pressed', async ({ page }) => {
  74  |     const initialX = await page.evaluate(() => {
  75  |       return window.__game.player.position.x;
  76  |     });
  77  |     
  78  |     // Press A key
  79  |     await page.keyboard.down('KeyA');
  80  |     await page.waitForTimeout(100);
  81  |     await page.keyboard.up('KeyA');
  82  |     
  83  |     // Wait for physics update
  84  |     await page.waitForTimeout(100);
  85  |     
  86  |     const finalX = await page.evaluate(() => {
  87  |       return window.__game.player.position.x;
  88  |     });
  89  |     
  90  |     // Should have moved left (x should decrease)
  91  |     expect(finalX).toBeLessThan(initialX);
  92  |   });
  93  |   
  94  |   test('should move right when D is pressed', async ({ page }) => {
  95  |     const initialX = await page.evaluate(() => {
  96  |       return window.__game.player.position.x;
  97  |     });
  98  |     
  99  |     // Press D key
  100 |     await page.keyboard.down('KeyD');
  101 |     await page.waitForTimeout(100);
  102 |     await page.keyboard.up('KeyD');
  103 |     
  104 |     // Wait for physics update
  105 |     await page.waitForTimeout(100);
  106 |     
  107 |     const finalX = await page.evaluate(() => {
  108 |       return window.__game.player.position.x;
  109 |     });
  110 |     
  111 |     // Should have moved right (x should increase)
```