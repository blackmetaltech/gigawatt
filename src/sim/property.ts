// Property: the hall shells and floor space the player has paid for. Part of net worth.
import type { GameState } from '../types';

/** Fixed cost of a new hall (shell, slab, containment), on top of the per-slot price. */
export const HALL_SHELL_USD = 2_000_000;
/** Price of one rack slot of floor space, the same for a new hall and for a later expansion. */
export const HALL_SLOT_USD = 250_000;
/** Floor space is sold in units of this many rack slots. */
export const FLOOR_UNIT_SLOTS = 10;
export const FLOOR_UNIT_COST = HALL_SLOT_USD * FLOOR_UNIT_SLOTS;
export const floorCommissionMonths = (units: number) => 2 + Math.ceil(units / 5);

/**
 * What the player paid for hall shells and floor space, carried at cost.
 *
 * A datacentre shell is a long-lived asset: it loses a few percent over the eight years of a
 * campaign, so within the game it does not depreciate. Floor space on order (an expansion that has
 * not been commissioned) counts at cost as well, exactly like paid-for goods still in transit.
 * Equipment and racks in a hall are valued separately (see assetValue).
 */
export function propertyValue(g: GameState): number {
  let v = 0;
  for (const hall of g.halls) {
    v += HALL_SHELL_USD + HALL_SLOT_USD * hall.rackSlots;
    for (const e of hall.expansions ?? []) v += e.units * FLOOR_UNIT_COST;
  }
  return v;
}
