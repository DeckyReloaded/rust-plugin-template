import { ButtonItem, PanelSection, PanelSectionRow } from "@decky/ui";
import { addEventListener, removeEventListener, callable, definePlugin, toaster } from "@decky/api";
import { useState } from "react";
import { FaRust } from "react-icons/fa";

// Methods of the backend in Rust (backend/src/main.rs): arguments, then the answer.
const add = callable<[first: number, second: number], number>("add");
const count = callable<[], number>("count");

function Content() {
  const [sum, setSum] = useState<number | undefined>();
  const [calls, setCalls] = useState<number | undefined>();

  return (
    <PanelSection title="Backend in Rust">
      <PanelSectionRow>
        <ButtonItem layout="below" onClick={async () => setSum(await add(Math.random(), Math.random()))}>
          {sum ?? "Add two numbers"}
        </ButtonItem>
      </PanelSectionRow>
      <PanelSectionRow>
        <ButtonItem layout="below" onClick={async () => setCalls(await count())}>
          {calls === undefined ? "Count, kept in settings" : `Counted ${calls}`}
        </ButtonItem>
      </PanelSectionRow>
    </PanelSection>
  );
}

export default definePlugin(() => {
  // the backend emits this when a game starts (DeckyReloaded only)
  const listener = addEventListener<[app: number]>("game_start", (app) => {
    toaster.toast({ title: "Example Plugin", body: `Game ${app} started` });
  });

  return {
    name: "Example Plugin",
    titleView: <div>Example Plugin</div>,
    content: <Content />,
    icon: <FaRust />,
    onDismount() {
      removeEventListener("game_start", listener);
    },
  };
});
