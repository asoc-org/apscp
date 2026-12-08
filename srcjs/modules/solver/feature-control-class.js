/** Import dependencies */
// Tom Select module
import "tom-select/dist/css/tom-select.bootstrap5.css";
import TomSelect from 'tom-select/dist/js/tom-select.complete.min.js';
// classes to create components
import {FeatureSetting} from "./feature-setting-class.js";
import {createButtonGroups} from "../utils/element.js";
// utility functions
import {projectSelectOptions} from "../utils/projectSelectOptions.js";
import {toArray} from "../utils/misc.js";
// styling
import "./css/solver-control.css";
import "./css/solver-settings.css";
import "./css/feature-control.css";
import "../utils/css/tom-select.css";

/** Class representing the control for multiple features. */
export class FeatureControl {

  // private fields

  /**
   * Array of zone names.
   * @type {Array<string>}
   */
  _zones;

  /**
   * Select element indicating which features are displayed in the menu.
   * @type {Array<string>}
   */
  _select;

  /**
   * Map of settings.
   * @type {Map<FeatureSetting>}
   */
  _settings = new Map();

  /**
   * Object used to temporarily store settings for select menu.
   * @type {Object}
   */
  _cache;

  /**
   * Construct a new FeatureControl object.
   * @param {object} project - Object with various types of objects.
   * @param {Array<Object>} project.features - Array of feature objects.
   * @param {Array<number>} featureTargetChoices - Array of numbers used to
   * define the potential values for setting feature targets.
   * @param {Array<number>} featureWeightChoices - Array of numbers used to
   * define the potential values for setting feature weights.
   * @return {void}
   */
  constructor(project, featureTargetChoices, featureWeightChoices) {
    // initialize fields
    this._zones = project.zones;
    // create feature setting objects
    for (let i = 0; i < project.features.length; ++i) {
      this._settings.set(
        project.features[i].id,
        new FeatureSetting(
          project.features[i], project.zones,
          featureTargetChoices, featureWeightChoices
        )
      );
    }
    // cache options for select menu
    this._cache = projectSelectOptions(
      project, true, false, false, false, false, true
    );
    // set starting options
    this._cache.items = Array();
    for (let i = 0; i < project.features.length; ++i) {
      for (let j = 0; j < project.features[i].themes.length; ++j) {
        if (
          project.features[i].themes[j].name ===
            this._cache.optgroups[1].value
        ) {
          this._cache.items.push(project.features[i].id);
        }
      }
    }
  }

  /**
   * Create and append a HTML element for this object to another HTML element.
   * @param {HTMLElement} element - HTML element.
   * @return {void}
   */
  appendTo(element) {
    // create container
    let el = document.createElement("div");
    el.classList.add("feature-control", "solver-control");
    // create menu element
    let menuElement = document.createElement("div");
    menuElement.classList.add(
      "feature-settings", "solver-settings", "well", "well-sm"
    );
    // create buttons to adjust set settings for multiple features
    let buttonsElement = createButtonGroups(
      this._zones,
      ["On", "Off"],
      this._zones.map((x) => `var(--zone-${x}-primary)`),
      this._zones.map(
        (x) => {return ["on", "off"].map(
          (y) => {return `Toggle ${y} all settings for the ${x} zone.`}
        )}
      )
    );
    buttonsElement
      .querySelectorAll("button")
      .forEach((x) => {
        x.addEventListener("click", () => {
          let index = Number(x.getAttribute("data-group-index"));
          if (x.getAttribute("data-label") === "On") {
            this.switchOnZoneForFeaturesInMenu(index);
          } else {
            this.switchOffZoneForFeaturesInMenu(index);
          }
        });
      });
    // create feature setting objects and add them to the menu
    this._settings.forEach(x => x.appendTo(menuElement));
    // create select menu
    this._select = document.createElement("select");
    this._select.setAttribute("multiple", "");
    this._select.setAttribute("placeholder", "Choose features...");
    // append elements to container
    el.appendChild(this._select);
    el.appendChild(buttonsElement);
    el.appendChild(menuElement);
    element.appendChild(el);
    // initialize select menu
    let triggerItemRemove = true;
    new TomSelect(this._select, {
      items: this._cache.items,
      options: this._cache.options,
      create: false,
      dropdownParent: "body",
      labelField: "name",
      searchField: ["name"],
      maxOptions: null,
      sortField: "sort",
      closeAfterSelect: false,
      optgroups: this._cache.optgroups,
      optgroupField: "group",
      plugins: {
        checkbox_options: {}
      },
      render: {
        optgroup_header: function(data, escape) {
          // determine if all options for group are checked
          const groupOptions =
            Object.values(this.options)
            .filter(x => x.group.includes(data.value));
          const values = toArray(this.getValue());
          const allChecked =
            groupOptions.length > 0 &&
            groupOptions.every(x => values.includes(x.value));
          return "" +
            "<div class=\"optgroup-header\" " +
            `data-group="${escape(data.value)}">` +
            "<input type=\"checkbox\" class=\"tomselect-checkbox\"" +
            `${allChecked ? "checked" : ""}>` +
            `<span>${escape(data.value)}</span></div>`;
        }
      },
      onInitialize: function() {
        // event listeners for checkboxes in option group headers
        this.dropdown.addEventListener("click", (e) => {
          if (
            e.target &&
            e.target.parentNode.classList.contains("optgroup-header")
          ) {
            // define variables
            let group = e.target.parentNode.getAttribute("data-group");
            let checkbox = e.target.parentNode.children[0];
            // if clicked on text label, then alter checkbox
            if (!e.target.classList.contains("tomselect-checkbox")) {
              checkbox.checked = !checkbox.checked;
            }
            // determine if items should be added or removed
            let isChecked = checkbox.checked;
            // add or remove items
            for (const id in this.options) {
              if (this.options[id].group.includes(group)) {
                if (isChecked) {
                  this.addItem(this.options[id].value);
                } else {
                  this.removeItem(this.options[id].value);
                }
              }
            }
            // keep the dropdown open after clicking the group checkbox
            e.stopPropagation();
          }
        });
      },
      onItemAdd: (value) => {
        // handle value
        if (value === "_selectall") {
          // if value for is select all item, then select all items
          let items = Array();
          for (
            const [key, value] of
            Object.entries(this._select.tomselect.options)
          ) {
            if (key !== "_selectall") {
              this._select.tomselect.addItem(key);
            }
          }
          // refresh options
          this._select.tomselect.close();
          this._select.tomselect.refreshItems();
          this._select.tomselect.open();
        } else {
          // otherwise, only select relevant item
          let x = this._settings.get(value);
          if (x) {
            x.element.style.display = "block";
          }
        }
      },
      onItemRemove: (value) => {
        // handle value
        if (value === "_selectall" && triggerItemRemove) {
          // if value is for select all item, then deselect all items
          this._select.tomselect.clear();
          this._select.tomselect.close();
          this._select.tomselect.refreshItems();
          this._select.tomselect.open();
        } else {
          // otherwise, find element for value
          let x = this._settings.get(value);
          if (x) {
            // hide value
            x.element.style.display = "none";
            // uncheck select all checkbox
            triggerItemRemove = false;
            this._select.tomselect.removeItem("_selectall");
            triggerItemRemove = true;
          }
        }
      }
    });
    // make selected options visible on menu
    this._cache.items.forEach((value) => {
      let x = this._settings.get(value);
      if (x) {
        x.element.style.display = "block";
      }
    });
    // define event listeners for copy buttons
    this._settings.forEach((x) => {
      x._copy.addEventListener("click", () => {
        // apply sider values to active features
        this._select.tomselect.getValue().forEach((y) => {
          this._settings.get(y).copy(x);
        });
      });
    });
    // free memory
    this._cache = undefined;
  }

  /**
   * Synchronize settings. This method is used to update the
   * feature status bars to reflect changes to the lock settings.
   * @param {object} data - Data frame with new status bar values.
   * @param {object} data.id - Feature identifier.
   * @param {object} data.[*] - Value for each feature in each zone.
   * @return {void}
   */
  sync(data) {
    for (let i = 0; i < data.id.length; ++i) {
      this._settings.get(data.id[i]).setHeldStatus(
        this._zones.map(x => data[x][i])
      );
    }
  }

  /**
   * Switch on all features that are displayed in the menu.
   * @param {integer} index - Zone index.
   * @return {void}
  */
  switchOnZoneForFeaturesInMenu(index) {
    this
      .getFeaturesInMenu()
      .forEach((x) => this._settings.get(x).switchOnZone(index));
  }

  /**
   * Switch off all features that are displayed in the menu.
   * @param {integer} index - Zone index.
   * @return {void}
   */
  switchOffZoneForFeaturesInMenu(index) {
    this
      .getFeaturesInMenu()
      .forEach((x) => this._settings.get(x).switchOffZone(index));
  }

  /**
   * Get all features selected in menu.
   * @return {Array<FeatureSetting>}
   */
  getFeaturesInMenu() {
    return toArray(this._select.tomselect.getValue())
      .filter(x => x !== "_selectall");
  }

  /**
   * Get settings for generating a solution.
   * @return {object}
   */
  getSettings() {
    let settings = [...this._settings.values()];
    return {
      id:
        settings
        .map(x => Array(this._zones.length).fill(x.id))
        .flat(1),
      name:
        settings
        .map(x => Array(this._zones.length).fill(x.name))
        .flat(1),
      column:
        settings
        .map(x => Array(this._zones.length).fill(x.column))
        .flat(1),
      zone:
        settings
        .map(x => this._zones)
        .flat(1),
      target:
        settings
        .map(x => x.targets)
        .flat(1),
      weight:
        settings
        .map(x => x.weights)
        .flat(1)
    };
  }

}
