import { createElement } from "lwc";
import TouchCounter from "c/touchCounter";

describe("c-touch-counter", () => {
  afterEach(() => {
    while (document.body.firstChild) {
      document.body.removeChild(document.body.firstChild);
    }
  });

  it("counts a touch and resets the count", async () => {
    const element = createElement("c-touch-counter", {
      is: TouchCounter
    });
    document.body.appendChild(element);

    element.shadowRoot.querySelector(".pad").click();
    await Promise.resolve();

    let countLabels = Array.from(
      element.shadowRoot.querySelectorAll(".countText")
    ).map((label) => label.textContent);
    expect(countLabels).toContain("चालू जप संख्या : 1");
    expect(countLabels).toContain("एकूण जप संख्या : 1");

    element.shadowRoot.querySelector("lightning-button").click();
    await Promise.resolve();

    countLabels = Array.from(
      element.shadowRoot.querySelectorAll(".countText")
    ).map((label) => label.textContent);
    expect(countLabels).toContain("चालू जप संख्या : 0");
    expect(countLabels).toContain("एकूण जप संख्या : 0");
  });
});
