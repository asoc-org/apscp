/** Import dependencies */
// Datatable module
import DataTable from "datatables.net-bs5";
import "datatables.net-bs5/css/dataTables.bootstrap5.min.css";
import "datatables.net-columncontrol-dt";
import "datatables.net-columncontrol-dt/css/columnControl.dataTables.min.css";
// utility functions
import {seq} from "../utils/misc.js";
/**
 * Create a table for displaying summary metrics.
 * @param {Array<string>} zones - Array of zone names.
 * @return {HTMLelement}
 */
export function createSummaryTable(zones) {
  return createGenericTable(zones, "Statistic");
}

/**
 * Create a table for displaying features metrics.
 * @param {Array<string>} zones - Array of zone names.
 * @return {HTMLelement}
 */
export function createFeaturesTable(zones) {
  // create table
  let el = document.createElement("table");
  // create head
  let head = document.createElement("thead");
  // create top header
  let h1 = document.createElement("tr");
  /// add feature column name
  let c11 = document.createElement("th");
  c11.setAttribute("colspan", 2);
  c11.classList.add("dt-head-center");
  c11.setAttribute("data-dt-order", "disable");
  c11.innerText = "Feature";
  h1.appendChild(c11);
  /// add zone column names
  for (let j = 0; j < zones.length; ++j) {
    let c1x = document.createElement("th");
    c1x.setAttribute("colspan", 4);
    c1x.classList.add("dt-head-center");
    c1x.setAttribute("data-dt-order", "disable");
    c1x.innerText = zones[j];
    h1.appendChild(c1x);
  }
  // create bottom header
  let h2 = document.createElement("tr");
  /// add name column name
  let c21 = document.createElement("th");
  c21.setAttribute("colspan", 1);
  c21.classList.add("dt-head-center");
  c21.innerText = "Name";
  h2.appendChild(c21);
  /// add theme column name
  let c22 = document.createElement("th");
  c22.setAttribute("colspan", 1);
  c22.classList.add("dt-head-center");
  c22.innerText = "Theme";
  h2.appendChild(c22);
  for (let j = 0; j < zones.length; ++j) {
    /// add locked column name
    let c23 = document.createElement("th");
    c23.setAttribute("colspan", 1);
    c23.classList.add("dt-head-center");
    c23.innerText = "Locked";
    h2.appendChild(c23);
    /// add target column name
    let c24 = document.createElement("th");
    c24.setAttribute("colspan", 1);
    c24.classList.add("dt-head-center");
    c24.innerText = "Target";
    h2.appendChild(c24);
    /// add held column name
    let c25 = document.createElement("th");
    c25.setAttribute("colspan", 1);
    c25.classList.add("dt-head-center");
    c25.innerText = "Held";
    h2.appendChild(c25);
    /// add met column name
    let c26 = document.createElement("th");
    c26.setAttribute("colspan", 1);
    c26.classList.add("dt-head-center");
    c26.innerText = "Met";
    h2.appendChild(c26);
  }
  // create body
  let body = document.createElement("tbody");
  let tr = document.createElement("tr");
  for (let i = 0; i < 2 + (4 * zones.length); ++i) {
    let td = document.createElement("td");
    td.innerText = "NA";
    tr.appendChild(td);
  }
  // assemble table
  head.appendChild(h1);
  head.appendChild(h2);
  el.appendChild(head);
  body.appendChild(tr);
  el.appendChild(body);
  // return table
  return new DataTable(el, {
    paging: false,
    scrollY: "500px",
    scrollResize: true,
    scrollCollapse: true,
    // searching: false,
    order: false,
    layout: {topEnd: null},
    columnControl: [
      {target: 0, content: ["spacer"]}
    ],
    columnDefs: [
      // set column alignment
      {targets: [0, 1], className: "dt-left"},
      {targets: seq(2, tr.children.length), className: "dt-center"},
      // add tick and cross icons to indicate if targets are met
      {
        targets: seq(2 + 3, tr.children.length, 4),
        render: function (data, type, row) {
          if (type === "display") {
              const icons = {
                met: "<i class=\"fa fa-circle-check color-success\" ></i>",
                unmet: "<i class=\"fa fa-circle-xmark color-failure\"></i>"
              };
              return icons[data] || data;
          }
          return data;
        }
      }
    ]
  });
}

/**
 * Create a table for displaying locks metrics.
 * @param {Array<string>} zones - Array of zone names.
 * @return {HTMLelement}
 */
export function createLocksTable(zones) {
  return createGenericTable(zones, "Lock");
}

/**
 * Create a table for displaying costs metrics.
 * @param {Array<string>} zones - Array of zone names.
 * @return {HTMLelement}
 */
export function createCostsTable(zones) {
  return createGenericTable(zones, "Cost");
}

/**
 * Create a generic table for displaying metrics.
 * @param {Array<string>} zones - Array of zone names.
 * @param {string} type - Type of data being displayed.
 * Defaults to `"Statistic"`.
 * @return {HTMLelement}
 */
function createGenericTable(zones, type = "Statistic") {
  // create table
  let el = document.createElement("table");
  // create head
  let head = document.createElement("thead");
  // create top header
  let h1 = document.createElement("tr");
  let c11 = document.createElement("th");
  c11.setAttribute("colspan", 1);
  c11.classList.add("dt-head-center");
  c11.setAttribute("data-dt-order", "disable");
  c11.innerText = type;
  h1.appendChild(c11);
  for (let j = 0; j < zones.length; ++j) {
    let c1x = document.createElement("th");
    c1x.setAttribute("colspan", 2);
    c1x.classList.add("dt-head-center");
    c1x.setAttribute("data-dt-order", "disable");
    c1x.innerText = zones[j];
    h1.appendChild(c1x);
  }
  // create bottom header
  let h2 = document.createElement("tr");
  let c21 = document.createElement("th");
  c21.setAttribute("colspan", 1);
  c21.innerText = "Name";
  h2.appendChild(c21);
  for (let j = 0; j < zones.length; ++j) {
    let c22 = document.createElement("th");
    c22.setAttribute("colspan", 1);
    c22.classList.add("dt-head-center");
    c22.innerText = "Locked";
    h2.appendChild(c22);
    let c23 = document.createElement("th");
    c23.setAttribute("colspan", 1);
    c23.classList.add("dt-head-center");
    c23.innerText = "Held";
    h2.appendChild(c23);
  }
  // create body
  let body = document.createElement("tbody");
  let tr = document.createElement("tr");
  for (let i = 0; i < 1 + (2 * zones.length); ++i) {
    let td = document.createElement("td");
    td.innerText = "NA";
    tr.appendChild(td);
  }
  // assemble table
  head.appendChild(h1);
  head.appendChild(h2);
  el.appendChild(head);
  body.appendChild(tr);
  el.appendChild(body);
  // return table
  return new DataTable(el, {
    paging: false,
    scrollY: "500px",
    scrollResize: true,
    scrollCollapse: true,
    // searching: false,
    order: false,
    layout: {topEnd: null},
    columnControl: [
      {target: 0, content: ["spacer"]}
    ],
    columnDefs: [
      {targets: [0], className: "dt-left"},
      {targets: seq(1, tr.children.length), className: "dt-center"}
    ]
  });
}
