import { createElement } from "lwc";
import RunawayButton from "c/runawayButton";

describe("c-runaway-button", () => {
  afterEach(() => {
    while (document.body.firstChild) {
      document.body.removeChild(document.body.firstChild);
    }
  });

  it("changes the button label on hover and restores it when the pointer leaves", async () => {
    const element = createElement("c-runaway-button", {
      is: RunawayButton
    });
    document.body.appendChild(element);

    const button = element.shadowRoot.querySelector("lightning-button");
    expect(button.label).toBe("NO then Catch Me!");

    button.dispatchEvent(new MouseEvent("mouseover", { bubbles: true }));
    await Promise.resolve();
    expect(button.label).toBe("You catched me!, Yes I'm yours! 💘");

    button.dispatchEvent(new MouseEvent("mouseleave", { bubbles: true }));
    await Promise.resolve();
    expect(button.label).toBe("NO then Catch Me!");
  });
});
