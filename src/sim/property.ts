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
/** Rack slots of the hall every new game starts with (a given, not bought). */
export const START_HALL_SLOTS = 40;
/** What a new hall costs: the shell plus every rack slot of floor space. */
export const hallPrice = (slots: number): number => HALL_SHELL_USD + HALL_SLOT_USD * slots;

/**
 * What the player paid for hall shells and floor space, carried at cost.
 *
 * Only property the player bought is an asset: the hall the company starts with, and any hall or
 * floor a scenario hands over, was never paid for and has `paidUSD` unset, so it is worth 0 here.
 * (Counting it would add about $12M of unpaid assets to a new game and raise the board's baseline,
 * and with it every yearly revenue target.) Floor space on order counts at what was paid, like
 * paid-for goods in transit.
 *
 * Why at cost and not written down like plant (0.6) and stock (0.8): in this model equipment is
 * written down because it ages out (see rackResidualUSD), while land and buildings are not written
 * down; a datacentre shell loses a few percent over the eight years of a campaign, so cost is the
 * honest book value. Equipment and racks inside a hall are valued separately (see assetValue).
 */
export function propertyValue(g: GameState): number {
  let v = 0;
  for (const hall of g.halls) v += hall.paidUSD ?? 0;
  return v;
}
