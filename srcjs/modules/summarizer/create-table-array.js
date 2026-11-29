/** Import dependencies */
// utility functions
import {roundToDigits} from "../utils/math.js";

/**
 * Create a table array for displaying summary metrics.
 * @param {object} solution - Solution object.
 * @param {string} type - Type of metrics to display. Available options
 * include `"absolute"` and `"relative"`. Defaults to `"relative"`.
 * @return {Array<Array<string/number>>}
 */
export function createSummaryTableArray(solution, type = "relative") {
  let out = new Array();
  out.push(createGenericTableArray(solution.metrics.coverage, type)[0]);
  out.push(createGenericTableArray(solution.metrics.performance, type)[0])
  return out;
}

/**
 * Create a table array for displaying locks metrics.
 * @param {object} solution - Solution object.
 * @param {string} type - Type of metrics to display. Available options
 * include `"absolute"` and `"relative"`. Defaults to `"relative"`.
 * @return {Array<Array<string/number>>}
 */
export function createLocksTableArray(solution, type = "relative") {
  return createGenericTableArray(solution.metrics.locks, type);
}

/**
 * Create a table array for displaying costs metrics.
 * @param {object} solution - Solution object.
 * @param {string} type - Type of metrics to display. Available options
 * include `"absolute"` and `"relative"`. Defaults to `"relative"`.
 * @return {Array<Array<string/number>>}
 */
export function createCostsTableArray(solution, type = "relative") {
  return createGenericTableArray(solution.metrics.costs, type);
}

/**
 * Create a table array for displaying features metrics.
 * @param {object} solution - Solution object.
 * @param {Map<string,Array<string>>} themes - Map indicating the features
 * associated with each theme.
 * @param {string} type - Type of metrics to display. Available options
 * include `"absolute"` and `"relative"`. Defaults to `"relative"`.
 * @return {Array<Array<string/number>>}
 */
export function createFeaturesTableArray(solution, themes, type = "relative") {
  // initialize array
  let out = new Array();
  let zones = Object.keys(solution.metrics.features.locked);
  let v;
  let i;
  // add rows
  for (const theme of themes.keys()) {
    let ids = themes.get(theme);
    for (const id of ids) {
      // initialize row
      i = solution.metrics.features.id.indexOf(id);
      let row = new Array();
      // add name
      row.push(solution.metrics.features.name[i]);
      // add theme
      row.push(theme);
      // add columns for each zone
      for (let j = 0; j < zones.length; ++j) {
        // add locked column
        v = solution.metrics.features.locked[zones[j]][i];
        if (type === "relative") {
          v =
            Math.round((v / solution.metrics.features.total[i]) * 100) + "%";
        } else {
          v = roundToDigits(v, 2);
        }
        row.push(v);
        // add target column
        v = solution.metrics.features.target[zones[j]][i];
        if (type === "relative") {
          v =
            Math.round((v / solution.metrics.features.total[i]) * 100) + "%";
        } else {
          v = roundToDigits(v, 2);
        }
        row.push(v);
        // add held column
        v = solution.metrics.features.held[zones[j]][i];
        if (type === "relative") {
          v =
            Math.round((v / solution.metrics.features.total[i]) * 100) + "%";
        } else {
          v = roundToDigits(v, 2);
        }
        row.push(v);
        // add met column
        v =
          solution.metrics.features.held[zones[j]][i] >=
          solution.metrics.features.target[zones[j]][i] ? "met" : "unmet";
        row.push(v);
      }
      // add row
      out.push(row);
    }
  }
  // return output
  return out;
}

/**
 * Create a table array from metric data
 * @param {object} metric - Metric object.
 * @param {Array<string>} metric.name - Metric object.
 * @param {Array<string>} metric.id - Metric object.
 * @param {Array<string>} metric.units - Metric object.
 * @param {Array<number>} metric.total - Metric object.
 * @param {Array<Array<number>>} metric.held - Metric object.
 * @param {Array<Array<number>>} metric.locked - Metric object.
 * @param {string} type - Type of metrics to display. Available options
 * include `"absolute"` and `"relative"`. Defaults to `"relative"`.
 * @return {Array<Array<string/number>>}
 */
function createGenericTableArray(metric, type = "relative") {
  // initialize array
  let out = new Array();
  let zones = Object.keys(metric.locked);
  let v;
  // add rows
  for (let i = 0; i < metric.name.length; ++i) {
    // initialize row
    let row = new Array();
    // add name
    row.push(metric.name[i]);
    // add columns for each zone
    for (let j = 0; j < zones.length; ++j) {
      // add lock column
      v = metric.locked[zones[j]][i];
      if (type === "relative") {
        v = Math.round((v / metric.total[i]) * 100) + "%";
      } else {
        v = roundToDigits(v, 2);
      }
      row.push(v);
      // add held column
      v = metric.held[zones[j]][i];
      if (type === "relative") {
        v = Math.round((v / metric.total[i]) * 100) + "%";
      } else {
        v = roundToDigits(v, 2);
      }
      row.push(v);
    }
    // add row
    out.push(row);
  }
  // return output
  return out;
}
