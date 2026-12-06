import { describe, it, expect } from 'vitest';
import { useGame } from '../store';
import { selectNetWorth } from './selectors';
import { assetValue } from '../sim/lifecycle';
import { HALL_SHELL_USD, HALL_SLOT_USD, START_HALL_SLOTS, FLOOR_UNIT_COST, hallPrice, propertyValue } from '../sim/property';
import { migrate, SAVE_VERSION } from './persistence';
import { boardTarget } from '../sim/systems/board';
import { SCENARIOS } from '../env/scenarios';
import * as ENV from '../env/env';

const st = () => useGame.getState();
const g = () => st().game;
const nw = () => selectNetWorth(g());
const rich = () => { st().newGame(3); useGame.setState((s) => ({ game: { ...s.game, cash: 5e9 } })); };

describe('net worth counts the halls and floor the player paid for, and only those', () => {
  it('a new game owns no property: the starting hall was given, not bought', () => {
    st().newGame(3);
    expect(g().halls[0].rackSlots).toBe(START_HALL_SLOTS);
    expect(propertyValue(g())).toBe(0);
  });

  // board.baseNW as measured on master before property counted (seed 9, operator mode, after the first month).
  // Equal numbers mean the board's yearly revenue targets did not move.
  const BASE_NW_ON_MASTER: Record<string, number> = {
    default: 50302090, classic: 50302090, lean: 8302090, 'gold-rush-2025': 250302090,
    'stress-all-racks': 49694418202.50001, supercomputer: 49787312483.6, 'stress-campus': 199434608782.1,
  };
  it('every scenario starts with property 0 and the same board baseline and targets as before', () => {
    for (const sc of [undefined, ...SCENARIOS]) {
      const id = sc?.id ?? 'default';
      ENV.reset({ scenario: sc, mode: 'operator', seed: 9 });
      expect(propertyValue(g()), `${id}: property at start`).toBe(0);
      st().nextMonth();
      const base = g().board!.baseNW;
      expect(base, `${id}: baseNW`).toBeCloseTo(BASE_NW_ON_MASTER[id], 0);
      expect(boardTarget(base, 2), `${id}: first target`).toBe(boardTarget(BASE_NW_ON_MASTER[id], 2));
    }
  }, 120000);

  it('the price of a hall and of a floor unit is what it is carried at', () => {
    expect(FLOOR_UNIT_COST).toBe(HALL_SLOT_USD * 10);
    rich();
    const cashBefore = g().cash;
    expect(st().buildHall('H2', 'air', 40).ok).toBe(true);
    expect(cashBefore - g().cash).toBe(HALL_SHELL_USD + 40 * HALL_SLOT_USD);
    expect(cashBefore - g().cash).toBe(hallPrice(40));
  });

  it('buying a hall raises net worth by exactly what cash fell: it moves money into property', () => {
    rich();
    const cash0 = g().cash, nw0 = nw(), prop0 = propertyValue(g());
    expect(st().buildHall('H2', 'air', 40).ok).toBe(true);
    expect(cash0 - g().cash).toBe(hallPrice(40));
    expect(propertyValue(g()) - prop0).toBe(cash0 - g().cash);
    expect(nw()).toBeCloseTo(nw0, 0);                             // neither a loss nor a gain
    expect(nw() - nw0 + (cash0 - g().cash)).toBeCloseTo(cash0 - g().cash, 0);
  });

  it('floor space on order counts at what was paid, and still does once it is commissioned', () => {
    rich();
    const hall = g().halls[0].id;
    const cash0 = g().cash, nw0 = nw(), assets0 = assetValue(g());
    expect(st().expandHall(hall, 2).ok).toBe(true);
    expect(cash0 - g().cash).toBe(2 * FLOOR_UNIT_COST);
    expect(assetValue(g()) - assets0).toBe(2 * FLOOR_UNIT_COST);
    expect(propertyValue(g())).toBe(2 * FLOOR_UNIT_COST);       // the starting hall itself adds nothing
    expect(nw()).toBeCloseTo(nw0, 0);
    for (let i = 0; i < 6 && g().halls[0].expansions?.length; i++) st().nextMonth();
    expect(g().halls[0].expansions ?? []).toHaveLength(0);       // commissioned
    expect(g().halls[0].rackSlots).toBe(START_HALL_SLOTS + 20);
    expect(propertyValue(g())).toBe(2 * FLOOR_UNIT_COST);       // not counted twice
  });

  it('a hall that was bought and then extended is carried at shell + all its slots', () => {
    rich();
    expect(st().buildHall('H2', 'dlc', 20).ok).toBe(true);
    const id = g().halls[1].id;
    expect(st().expandHall(id, 1).ok).toBe(true);
    expect(propertyValue(g())).toBe(hallPrice(20) + FLOOR_UNIT_COST);
  });
});

describe('saves from before property counted', () => {
  it('load with the same board baseline; halls they bought are counted, the one they started with is not', () => {
    rich();
    expect(st().buildHall('H2', 'air', 40).ok).toBe(true);
    expect(st().buildHall('H3', 'dlc', 20).ok).toBe(true);
    expect(st().expandHall(g().halls[1].id, 1).ok).toBe(true);             // floor still on order
    const old: any = JSON.parse(JSON.stringify(g()));
    old.halls[0].rackSlots += 10;                                           // a commissioned floor unit on the starting hall
    for (const h of old.halls) delete h.paidUSD;                            // the old format knew nothing of it
    old.saveVersion = 2;
    old.board = { baseNW: 123_456_789, startMonth: 12, strikes: 1, reviews: [] };
    expect(migrate(old)).toBeNull();
    expect(old.saveVersion).toBe(SAVE_VERSION);
    expect(old.board.baseNW).toBe(123_456_789);                             // baseline untouched
    expect(old.board.strikes).toBe(1);
    expect(propertyValue(old)).toBe(FLOOR_UNIT_COST /* hall-1: 10 added slots */ + hallPrice(40) + hallPrice(20) + FLOOR_UNIT_COST /* on order */);
    expect(old.halls[0].paidUSD).toBe(FLOOR_UNIT_COST);
  });
  it('a save without any bought property gets no paid field and a property value of 0', () => {
    st().newGame(5);
    const old: any = JSON.parse(JSON.stringify(g())); old.saveVersion = 2;
    expect(migrate(old)).toBeNull();
    expect(propertyValue(old)).toBe(0);
    expect(old.halls[0].paidUSD).toBeUndefined();
  });
  it('migrating twice changes nothing', () => {
    rich(); st().buildHall('H2', 'air', 40);
    const s: any = JSON.parse(JSON.stringify(g())); s.saveVersion = 2; delete s.halls[1].paidUSD;
    migrate(s); const once = propertyValue(s); migrate(s);
    expect(propertyValue(s)).toBe(once);
  });
});
