/**
 * Generate parameters for a Tom Select widget based on a project.
 * @param {object} project - Project object.
 * @param {Array<object>} project.features - Array of Feature objects.
 * @param {Array<object>} project.locks - Array of Lock objects.
 * @param {Array<object>} project.costs - Array of Cost objects.
 * @param {Array<object>} project.solutions - Array of Solution objects.
 * @param {boolean} includeFeatures - Should features be included in the
 * output?
 * @param {boolean} includeCosts - Should costs be included in the
 * output?  Default to `TRUE`.
 * @param {boolean} includeLocks - Should locks be included in the
 * output?  Default to `TRUE`.
 * @param {boolean} includeSolutions - Should solutions be included in the
 * output? Default to `TRUE`.
 * @param {boolean} includeProducts - Should products be included in the
 * output? Default to `TRUE`.
 * @param {boolean} includeSelectAll - Should an option be included to
 * select all options? Default to `FALSE`.
 * output?
 * @return {object}
 */
export function projectSelectOptions(
  project,
  includeFeatures = true,
  includeCosts = true,
  includeLocks = true,
  includeSolutions = true,
  includeProducts = true,
  includeSelectAll = false
) {
  // initialize variables
  let n = 0;
  if (includeFeatures) {
    n += project.features.reduce((v, x) => v + x.layer.hidden === false, 0);
  }
  if (includeCosts) {
    n += project.costs.reduce((v, x) => v + x.layer.hidden === false, 0);
  }
  if (includeLocks) {
    n += project.locks.reduce((v, x) => v + x.layer.hidden === false, 0);
  }
  if (includeSolutions) {
    n += project.solutions.reduce((v, x) => v + x.layer.hidden === false, 0);
  }
  if (includeProducts) {
    n += project.products.reduce((v, x) => v + x.layer.hidden === false, 0);
  }
  let options = Array(n);
  let groups = new Set();
  let includeClass =
    (includeFeatures + includeCosts + includeLocks + includeSolutions +
      includeProducts) > 1;
  // define counters
  let i, j, k;
  k = 0;
  // if needed, add select all
  if (includeSelectAll === true) {
    options[k] = {
      value: "_selectall",
      name: "Select all",
      sort: "0-select-all-item",
      group: "Select all"
    };
    groups.add("Select all");
    ++k;
  }
  // if needed, add features
  if (includeFeatures) {
    for (i = 0; i < project.features.length; ++i) {
      if (project.features[i].layer.hidden === false) {
        options[k] = selectOption(project.features[i], includeClass);
        for (j = 0; j < options[k].group.length; ++j) {
          groups.add(options[k].group[j]);
        }
      }
      ++k;
    }
  }
  // if needed, add locks
  if (includeLocks) {
    for (i = 0; i < project.locks.length; ++i) {
      if (project.locks[i].layer.hidden === false) {
        options[k] = selectOption(project.locks[i], includeClass);
      }
      ++k;
    }
    groups.add("Locks");
  }
  // if needed, add costs
  if (includeCosts) {
    for (i = 0; i < project.costs.length; ++i) {
      if (project.costs[i].layer.hidden === false) {
        options[k] = selectOption(project.costs[i], includeClass);
      }
      ++k;
    }
    groups.add("Costs");
  }
  // if needed, add solutions
  if (includeSolutions) {
    for (i = 0; i < project.solutions.length; ++i) {
      if (project.solutions[i].layer.hidden === false) {
        options[k] = selectOption(project.solutions[i], includeClass);
      }
      ++k;
    }
    groups.add("Solutions");
  }
  // if needed, add solutions
  if (includeProducts) {
    for (i = 0; i < project.products.length; ++i) {
      if (project.products[i].layer.hidden === false) {
        options[k] = selectOption(project.products[i], includeClass);
      }
      ++k;
    }
    groups.add("Products");
  }
  // return object
  return {
    options: options,
    optgroups: Array.from(groups).map(x => {return {value: x}})
  };
}

/**
 * Create a Tom Select option for a project element.
 * @param {object} x - Object.
 * @param {string} x.id - Unique identifier.
 * @param {string} x.name - Name.
 * @param {string} x.class - Type of object.
 * @param {Array<object>} x.theme - Optional array of theme objects.
 * @param {string} x.themes.name - Name of theme.
 * @param {string} x.themes.zone - Zone associated with theme.
 * @return {object}
 */
export function selectOption(x, includeClass = true) {
  // initialize object
  let out = {value: x.id, name: x.name};
  // process group
  let group = x.class.charAt(0).toUpperCase() + x.class.slice(1) + "s";
  if (x.themes !== undefined) {
    // if object has themes, then add groups based on them
    if (includeClass) {
      out.group = x.themes.map(y => `${group} (${themeGroupName(y)})`).sort();
    } else {
      out.group = x.themes.map(y => themeGroupName(y)).sort();
    }
  } else {
    // otherwise, then add group based on class name
    out.group = group;
  }
  // process sort key
  let ord = [
    "Select all", "Features", "Locks", "Costs", "Solutions", "Products"
  ];
  let i = ord.indexOf(group) + 1;
  if (i < 0) {
    i = 999; // if class not recognized, then put it last
  }
  out.sort = `${i}-${x.name}`;
  // return object
  return out
}

/**
 * Create a group name for a theme.
 * @param {object} object - Theme object.
 * @param {string} object.name - Name of theme.
 * @param {string} object.zone - Zone associated with the theme.
 * @return {string}
 */
function themeGroupName(object) {
  if (typeof(object.zone) === "string") {
    return `${object.zone}: ${object.name}`;
  } else {
    return object.name;
  }
}
