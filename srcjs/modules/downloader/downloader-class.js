/** Import dependencies */
// Tom Select module
import "tom-select/dist/css/tom-select.bootstrap5.css";
import TomSelect from 'tom-select/dist/js/tom-select.complete.min.js';
// functions to create elements
import {projectSelectOptions} from "../utils/projectSelectOptions.js";
import {selectOption} from "../utils/projectSelectOptions.js";
// styling
import "./css/style.css";

/** Class representing an object for managing a map. */
export class Downloader {

  // private fields

  /**
   * Project metadata for layers.
   * @type {Map<string,string>}
   */
  _metadata;

  /**
   * HTML Element that contains the select input.
   * @type {HTMLElement}
   */
  _select;

  /**
   * HTML Element that contains the download button.
   * @type {HTMLElement}
   */
  _button;

  /**
   * Initialize object with project data.
   * @param {string} element - HTML element for navigation menu.
   * @param {Object} project - Object with various types of objects.
   * @param {Array<object>} project.features - Array of feature objects.
   * @param {Array<object>} project.costs - Array of cost objects.
   * @param {Array<object>} project.lock - Array of lock objects.
   * @param {Array<object>} project.solutions - Array of solutions objects.
   * @param {Array<object>} project.products - Array of products objects.
   * @return {void}
   */
  initialize(element, project) {
    // initialize fields
    this._select = element.querySelector(".downloader-select");
    this._button = element.querySelector(".downloader-button");

    // initialize button
    this._button.parentNode.setAttribute("disabled", "");

    // initialize select menu
    let selectOptions = projectSelectOptions(
      project, true, true, true, true, true, true
    );
    let triggerItemRemove = true;
    new TomSelect(this._select, {
      options: selectOptions.options,
      items: [],
      create: false,
      dropdownParent: "body",
      labelField: "name",
      searchField: ["name"],
      maxOptions: null,
      sortField: "sort",
      closeAfterSelect: false,
      optgroups: selectOptions.optgroups,
      optgroupField: "group",
      hidePlaceholder: true,
      plugins: {
        checkbox_options: {}
      },
      render: {
        optgroup_header: function(data, escape) {
          // determine if all options for group are checked
          const groupOptions =
            Object.values(this.options)
            .filter(x => x.group.includes(data.value));
          const values = this.getValue();
          const allChecked =
            groupOptions.length > 0 &&
            groupOptions.every(x => values.includes(x.value));
          // return HTML for header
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
          // otherwise, process a "real" item...
          // if selected contains at least one item,
          // then make sure button and link are not disabled
          this._button.removeAttribute("disabled");
          this._button.classList.remove("btn-disabled");
          // send R session information on selected values
          if (HTMLWidgets.shinyMode) {
            Shiny.setInputValue(
              `${element.id}_settings`,
              this._select.tomselect.getValue(),
              {priority: "event"}
            );
          }
        }
      },
      onItemRemove: (value) => {
        // handle select all item
        if (value === "_selectall" && triggerItemRemove) {
          // if value is for select all item, then deselect all items
          this._select.tomselect.clear();
          this._select.tomselect.close();
          this._select.tomselect.refreshItems();
          this._select.tomselect.open();
        } else {
          // otherwise, remove select all item
          triggerItemRemove = false;
          this._select.tomselect.removeItem("_selectall");
          triggerItemRemove = true;
        }
        // if select contains no items...
        if (this._select.tomselect.getValue().length === 0) {
          // then disable download button
          this._button.setAttribute("disabled", "");
          this._button.classList.add("btn-disabled");
        }
      }
    });
  }

  /**
   * Add project component.
  * @param {object} x - Project component object.
   * @return {void}
   */
  addProjectComponent(x) {
    // add solution to select elements
    this._select.tomselect.addOption(selectOption(x));
  }

}
