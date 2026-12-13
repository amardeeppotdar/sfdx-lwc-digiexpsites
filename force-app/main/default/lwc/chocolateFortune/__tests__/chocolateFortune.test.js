import { createElement } from "lwc";
import ChocolateFortune from "c/chocolateFortune";

describe("c-chocolate-fortune", () => {
  afterEach(() => {
    while (document.body.firstChild) {
      document.body.removeChild(document.body.firstChild);
    }
    jest.restoreAllMocks();
    jest.useRealTimers();
  });

  it("reveals a fortune, changes the background, and restores the chocolate after the animation", async () => {
    jest.useFakeTimers();
    jest.spyOn(Math, "random").mockReturnValue(0);

    const element = createElement("c-chocolate-fortune", {
      is: ChocolateFortune
    });
    document.body.appendChild(element);

    element.shadowRoot.querySelector("lightning-button").click();
    await Promise.resolve();

    expect(element.shadowRoot.querySelector(".fortune").textContent).toContain(
      "Your love will grow sweeter every day"
    );
    expect(element.shadowRoot.querySelector(".background").className).toContain(
      "bg-two"
    );
    expect(element.shadowRoot.querySelector(".chocolate").className).toContain(
      "broken"
    );

    jest.advanceTimersByTime(1500);
    await Promise.resolve();

    expect(element.shadowRoot.querySelector(".chocolate").className).toBe(
      "chocolate"
    );
  });
});
