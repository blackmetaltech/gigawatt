import { describe, it, expect } from 'vitest';
import { useGame } from '../store';
import { selectNetWorth } from './selectors';
import { assetValue } from '../sim/lifecycle';
import { HALL_SHELL_USD, HALL_SLOT_USD, propertyValue } from '../sim/property';
import { FLOOR_UNIT_COST } from './pricing';

const st = () => useGame.getState();
const g = () => st().game;
const nw = () => selectNetWorth(g());
const rich = () => { st().newGame(3); useGame.setState((s) => ({ game: { ...s.game, cash: 5e9 } })); };

describe('net worth counts halls and floor space', () => {
  it('the price the player pays for a hall is what it is carried at', () => {
    expect(FLOOR_UNIT_COST).toBe(HALL_SLOT_USD * 10);            // a floor unit is ten slots at the same per-slot price
    rich();
    const cashBefore = g().cash;
    expect(st().buildHall('H2', 'air', 40).ok).toBe(true);
    expect(cashBefore - g().cash).toBe(HALL_SHELL_USD + 40 * HALL_SLOT_USD);
  });

  it('building a hall moves cash into property instead of destroying net worth', () => {
    rich();
    const before = nw();
    expect(st().buildHall('H2', 'air', 40).ok).toBe(true);
    expect(g().cash).toBeLessThan(before - 11_000_000);            // the money really left the bank
    expect(nw()).toBeCloseTo(before, 0);                           // ...and is still worth what it bought
  });

  it('floor space on order counts while it is being built and after it is commissioned', () => {
    rich();
    const hall = g().halls[0].id;
    const assetsBefore = assetValue(g());
    const nwBefore = nw();
    expect(st().expandHall(hall, 2).ok).toBe(true);
    expect(assetValue(g()) - assetsBefore).toBeCloseTo(2 * FLOOR_UNIT_COST, 0);
    expect(nw()).toBeCloseTo(nwBefore, 0);
    for (let i = 0; i < 6 && g().halls[0].expansions?.length; i++) st().nextMonth();
    expect(g().halls[0].expansions ?? []).toHaveLength(0);         // commissioned
    expect(assetValue(g()) - assetsBefore).toBeCloseTo(2 * FLOOR_UNIT_COST, 0);
  });

  it('a hall is a hall: the one the player starts with is carried the same way', () => {
    rich();
    expect(propertyValue(g())).toBe(HALL_SHELL_USD + HALL_SLOT_USD * g().halls[0].rackSlots);
  });
});
