import { createElement } from "lwc";
import Xml2json from "c/xml2json";

describe("c-xml2json", () => {
  afterEach(() => {
    while (document.body.firstChild) {
      document.body.removeChild(document.body.firstChild);
    }
  });

  it("converts entered XML into formatted JSON", async () => {
    const element = createElement("c-xml2json", {
      is: Xml2json
    });
    document.body.appendChild(element);

    const input = element.shadowRoot.querySelector(".input");
    input.value = "<customer><name>Ada</name><tier>Gold</tier></customer>";
    input.dispatchEvent(new CustomEvent("input"));
    element.shadowRoot.querySelectorAll("button")[1].click();
    await Promise.resolve();

    expect(element.shadowRoot.querySelector(".text").value).toBe(
      JSON.stringify(
        {
          customer: {
            name: "Ada",
            tier: "Gold"
          }
        },
        null,
        2
      )
    );
  });
});
