/** Import dependencies */
// Tom Select module
import "tom-select/dist/css/tom-select.bootstrap5.css";
import TomSelect from "tom-select/dist/js/tom-select.complete.min.js";
// Datatables module
import DataTable from "datatables.net-bs5";
import "datatables.net-bs5/css/dataTables.bootstrap5.min.css";
import "datatables.net-columncontrol-dt";
import "datatables.net-columncontrol-dt/css/columnControl.dataTables.min.css";
// functions to create elements
import {createSummaryTableArray} from "./create-table-array.js";
import {createFeaturesTableArray} from "./create-table-array.js";
import {createLocksTableArray} from "./create-table-array.js";
import {createCostsTableArray} from "./create-table-array.js";
import {createSummaryTable} from "./table-scaffold.js";
import {createFeaturesTable} from "./table-scaffold.js";
import {createLocksTable} from "./table-scaffold.js";
import {createCostsTable} from "./table-scaffold.js";
import {createSummaryPanel} from "./create-summary-panel.js";
import {createFeaturesPanel} from "./create-features-panel.js";
import {createLocksPanel} from "./create-locks-panel.js";
import {createCostsPanel} from "./create-costs-panel.js";
// styling
import "./css/style.css";
import "./css/chart.css";
import "../utils/css/tom-select.css";

/** Class representing an object for generating a solution. */
export class Summarizer {

  /**
   * Map of solutions.
   * @type {Map<object>}
   */
  _solutions = new Map();

  /**
   * Array of zone names.
   * @type {Array<string>}
   */
  _zones;

  /**
   * Map indicating which features belong to each theme.
   * @type {Map<string,Array<string>>}
   */
  _themes = new Map();

  /**
   * HTML Element that contains the select input.
   * @type {HTMLElement}
   */
  _select;

  /**
   * HTML Element that contains the summary panel.
   * @type {HTMLElement}
   */
  _summaryPanel;

  /**
   * HTML Element that contains the features panel.
   * @type {HTMLElement}
   */
  _featuresPanel;

  /**
   * HTML Element that contains the locks panel.
   * @type {HTMLElement}
   */
  _locksPanel;

  /**
   * HTML Element that contains the costs panel.
   * @type {HTMLElement}
   */
  _costsPanel;

  /**
   * HTML Element that contains the tooltips.
   * @type {HTMLElement}
   */
  _tooltipsContainer;

  /**
   * HTML Element that contains the select input for the modal.
   * @type {HTMLElement}
   */
  _modalSelect;

  /**
   * Value denoting the selected radio option.
   * @type {string}
   */
  _modalRadio = "relative";

  /**
   * Summary table for the modal.
   * @type {DataTable}
   */
  _modalSummaryTable;

  /**
   * Features table for the modal.
   * @type {DataTable}
   */
  _modalFeaturesTable;

  /**
   * Locks table for the modal.
   * @type {DataTable}
   */
  _modalLocksTable;

  /**
   * Costs table for the modal.
   * @type {DataTable}
   */
  _modalCostsTable;

  /**
   * Construct a new Solver object.
   * @return {void}
   */
  constructor() {}

  /**
   * Initialize Summarizer with HTML identifier and project data.
   * @param {HTMLElement} element - HTML element.
   * @param {object} project - Object with various types of objects.
   * @param {Array<object>} project.features - Array of feature objects.
   * @param {Array<object>} project.costs - Array of cost objects.
   * @param {Array<object>} project.locks - Array of lock objects.
   * @param {Array<object>} project.solutions - Array of solution objects.
   * @param {Array<string>} zoneColors - Array of colors for zones.
   * @param {Array<string>} zoneLockedColors - Array of colors for locked zones.
   * @return {void}
   */
  initialize(element, project, zoneColors, zoneLockedColors) {
    // initialize data fields
    for (let i = 0; i < project.solutions.length; ++i) {
      this._solutions.set(project.solutions[i].id, project.solutions[i]);
    }
    this._zones = project.zones;
    for (let i = 0; i < project.features.length; ++i) {
      for (let j = 0; j < project.features[i].themes.length; ++j) {
        if (this._themes.has(project.features[i].themes[j].name)) {
          this._themes
            .get(project.features[i].themes[j].name)
            .push(project.features[i].id);
        } else {
          this._themes.set(
            project.features[i].themes[j].name,
            [project.features[i].id]
          );
        }
      }
    }

    // initialize HTML fields
    this._select = element.querySelector(".summarizer-select");
    this._summaryPanel = element.querySelector(".summary-panel");
    this._featuresPanel = element.querySelector(".features-panel");
    this._locksPanel = element.querySelector(".locks-panel");
    this._costsPanel = element.querySelector(".costs-panel");
    this._tooltipsContainer = document.createElement("div");
    this._tooltipsContainer.id = `${element.id}-tooltips`;
    this._tooltipsContainer.classList.add("summarizer-tooltips");

    // assign styling to elements based on zone colors
    for (let i = 0; i < project.zones.length; ++i) {
      // widget element
      element.style.setProperty(
        `--zone-${project.zones[i]}-primary`,
        zoneColors[i]
      );
      element.style.setProperty(
        `--zone-${project.zones[i]}-secondary`,
        zoneLockedColors[i]
      );
      // tooltips container element
      this._tooltipsContainer.style.setProperty(
        `--zone-${project.zones[i]}-primary`,
        zoneColors[i]
      );
      this._tooltipsContainer.style.setProperty(
        `--zone-${project.zones[i]}-secondary`,
        zoneLockedColors[i]
      );
    }

    // append tooltips container to body
    document.body.appendChild(this._tooltipsContainer);

    // set default item
    let defaultItem = [];
    let defaultOptions = [];
    if (project.solutions.length > 0) {
      defaultItem.push(project.solutions[0].id);
      defaultOptions = project.solutions.map(
        (x) => {return {value: x.id, name: x.name}}
      )
    }

    // initialize select
    new TomSelect(this._select, {
      options: defaultOptions,
      items: defaultItem,
      create: false,
      dropdownParent: "body",
      labelField: "name",
      searchField: ["name"],
      maxItems: 1,
      maxOptions: null,
      sortField: "name",
      closeAfterSelect: true,
      onChange: (value) => {
        // show charts for solution
        this.showSolution(value)
        // update solution tables in modal
        this._modalSelect.tomselect.addItem(value);
      }
    });

    // initialize modal
    let modal = element
      .querySelector(".summarizer-modal-template")
      .content
      .querySelector(".modal")
      .cloneNode(true);
    this._modalSelect = modal.querySelector(".summarizer-modal-select");
    new TomSelect(this._modalSelect, {
      options: defaultOptions,
      items: defaultItem,
      create: false,
      labelField: "name",
      searchField: ["name"],
      maxItems: 1,
      maxOptions: null,
      sortField: "name",
      closeAfterSelect: true,
      onChange: (value) => {
        this.showSolutionTables(value, this._modalRadio);
      }
    });
    document.body.append(modal);

    // add event listeners to radio buttons
    modal
      .querySelectorAll(".modal-radio-container")
      .forEach(x => {
        x.addEventListener("change", (event) => {
          this._modalRadio = event.target.getAttribute("data-value");
          this.showSolutionTables(
            this._modalSelect.tomselect.getValue(),
            this._modalRadio
          );
        });
      });

    // initialize tables for modal
    this._modalSummaryTable = createSummaryTable(this._zones);
    this._modalFeaturesTable = createFeaturesTable(this._zones);
    this._modalCostsTable = createCostsTable(this._zones);
    this._modalLocksTable = createLocksTable(this._zones);

    // add event listener to search boxes
    modal
      .querySelector(".modal-search-summary-panel .modal-search-summary")
      .addEventListener("keyup", (event) => {
        this._modalSummaryTable.search(event.target.value).draw();
      });
    modal
      .querySelector(".modal-search-features-panel .modal-search-features")
      .addEventListener("keyup", (event) => {
        this._modalFeaturesTable.search(event.target.value).draw();
      });
    modal
      .querySelector(".modal-search-locks-panel .modal-search-locks")
      .addEventListener("keyup", (event) => {
        this._modalLocksTable.search(event.target.value).draw();
      });
    modal
      .querySelector(".modal-search-costs-panel .modal-search-costs")
      .addEventListener("keyup", (event) => {
        this._modalCostsTable.search(event.target.value).draw();
      });

    // add event listeners to modal tabs so that make search boxes visible
    modal.querySelectorAll(".tabbable ul.nav li a.nav-link").forEach(x => {
      x.addEventListener("click", (event) => {
        // find identifier for panel
        let v = event.target;
        if (v.nodeName === "I") {
          v = v.parentNode;
        }
        v = v.getAttribute("data-value");
        // update visibility of search boxes
        modal.querySelectorAll(".modal-search").forEach(el => {
          if (el.classList.contains(`modal-search-${v}`)) {
            el.style.display = "flex";
          } else {
            el.style.display = "none";
          }
        });
      });
    });

    // append tables to modal
    modal
      .querySelector(".summary-table-container")
      .appendChild(this._modalSummaryTable.table().container());
    modal
      .querySelector(".features-table-container")
      .appendChild(this._modalFeaturesTable.table().container());
    modal
      .querySelector(".costs-table-container")
      .appendChild(this._modalCostsTable.table().container());
    modal
      .querySelector(".locks-table-container")
      .appendChild(this._modalLocksTable.table().container());

    // if project contains at least one solution, then show first
    if (project.solutions.length > 0) {
      this.showSolution(project.solutions[0].id);
    }

  }

  /**
   * Add a solution.
   * @param {object} solution - Object that is a solution.
   * @param {boolean} show - Should solution be shown?
   * @return {void}
   */
  addSolution(solution, show = true) {
    // add solution to widget
    this._solutions.set(solution.id, solution);
    // update select with new solution
    this._select.tomselect.addOption(
      {value: solution.id, name: solution.name}
    );
    // update modal select with new solution
    this._modalSelect.tomselect.addOption(
      {value: solution.id, name: solution.name}
    );
    // if needed, show solution
    if (show === true) {
      this._select.tomselect.setValue(solution.id);
    }
  }

  /**
   * Show a solution.
   * @param {string} id - Identifier for solution.
   * @return {void}
   */
  showSolution(id) {
    // find solution based on identifier
    let solution = this._solutions.get(id);
    // if solution exists with identifier, replace content in panels
    if (solution) {
      // remove existing tooltips
      this._tooltipsContainer.replaceChildren();
      // replace charts
      this._summaryPanel.replaceChildren(
        createSummaryPanel(solution, this._zones, this._tooltipsContainer.id)
      );
      this._featuresPanel.replaceChildren(
        createFeaturesPanel(solution, this._themes, this._tooltipsContainer.id)
      );
      this._locksPanel.replaceChildren(
        createLocksPanel(solution, this._zones, this._tooltipsContainer.id)
      );
      this._costsPanel.replaceChildren(
        createCostsPanel(solution, this._zones, this._tooltipsContainer.id)
      );
      this.showSolutionTables(id, this._modalRadio);
    }
  }

  /**
   * Show tables for solution.
   * @param {string} id - Identifier for solution.
   * @param {string} type - Value indicating if solution tables should contain
   * "absolute"` or "relative"` values.
   * @return {void}
   */
  showSolutionTables(id, type) {
    // find solution
    let sol = this._solutions.get(id);
    // update tables with solution metrics
    this._modalSummaryTable
      .clear()
      .rows
      .add(createSummaryTableArray(sol, type))
      .draw();
    this._modalFeaturesTable
      .clear()
      .rows
      .add(createFeaturesTableArray(sol, this._themes, type))
      .draw();
    this._modalLocksTable
      .clear()
      .rows
      .add(createLocksTableArray(sol, type))
      .draw();
    this._modalCostsTable
      .clear()
      .rows
      .add(createCostsTableArray(sol, type))
      .draw();
  }
}
