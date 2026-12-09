export function RequiredMark() {
  return <span className="required-mark" aria-hidden="true"> *</span>;
}

export function RequiredField({ htmlFor, children, required = true }) {
  return <label htmlFor={htmlFor}>{children}{required && <RequiredMark />}</label>;
}

export function RequiredLegend() {
  return <p className="muted required-legend"><RequiredMark /> Required fields</p>;
}
