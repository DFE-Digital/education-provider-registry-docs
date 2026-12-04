// Behaviour from education-provider-registry-web, plus provider type 'Select all' and the download form.
// Everything here is an enhancement: with JavaScript off, the forms still work.
document.addEventListener("DOMContentLoaded", () => {

  // Sort results as soon as the order changes (education-provider-registry-web).
  const sortSelect = document.getElementById("sort");
  if (sortSelect instanceof HTMLSelectElement) {
    sortSelect.addEventListener("change", () => sortSelect.form?.submit());
  }

  // Autocomplete filters (education-provider-registry-web). Enhances the
  // select; choosing a value and applying filters adds it to those applied.
  document.querySelectorAll("[data-module='app-autocomplete']").forEach((select) => {
    if (typeof accessibleAutocomplete === "undefined") return;
    accessibleAutocomplete.enhanceSelectElement({
      selectElement: select,
      showAllValues: true,
      defaultValue: "",
      autoselect: false,
      placeholder: select.getAttribute("data-placeholder") || "",
    });

    const autocompleteInput = select.parentElement.querySelector(".autocomplete__input");
    autocompleteInput?.addEventListener("input", (event) => {
      if (event.target.value.trim() === "") select.value = "";
    });
  });

  // Provider type groups. "Select all" ticks or clears every type
  // in the group, shows a mixed state and keeps the "n selected" count current.
  document.querySelectorAll('[data-module="app-type-group"]').forEach((group) => {
    const allWrap = group.querySelector("[data-type-select-all]");
    const all = allWrap?.querySelector("input");
    const counter = group.querySelector("[data-type-selected-count]");
    const children = group.querySelectorAll('input[name="type"]:not(:disabled)');
    if (!all || children.length === 0) return;
    allWrap.hidden = false;

    const sync = () => {
      const checked = Array.from(children).filter((c) => c.checked).length;
      all.checked = checked === children.length;
      all.indeterminate = checked > 0 && checked < children.length;
      if (counter) counter.textContent = checked > 0 ? ", " + checked + " selected" : "";
    };
    all.addEventListener("change", () => {
      children.forEach((c) => { c.checked = all.checked; });
      sync();
    });
    children.forEach((c) => c.addEventListener("change", sync));
    sync();
  });

  // Download page: the version question doesn't apply to updates only.
  const scopeRadios = document.querySelectorAll('input[name="download-scope"]');
  const versionQuestion = document.getElementById("download-version-question");
  if (scopeRadios.length && versionQuestion) {
    const update = () => {
      const selected = document.querySelector('input[name="download-scope"]:checked');
      const updatesOnly = selected?.value === "updates";
      versionQuestion.hidden = updatesOnly;
      if (updatesOnly) versionQuestion.querySelectorAll("input:checked").forEach((r) => { r.checked = false; });
    };
    scopeRadios.forEach((radio) => radio.addEventListener("change", update));
    update();
  }
});
