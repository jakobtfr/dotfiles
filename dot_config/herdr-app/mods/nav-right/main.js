import { View, div } from "gpui-kit";
import { checking, closeOverlay, focused, panes, props, run, terminals } from "herdr";

const DIRECTION = "right";
const KEY = "ctrl-l";
const VIM_KEYS = new Set(["nvim", "vim", "vi", "fzf"]);
const VIM_NAME = /^g?\.?(view|l?n?vim?x?|fzf)(diff)?(-wrapped)?$|^neovim$|^vim$/i;

function isVimLike(program) {
  if (!program) return false;
  return VIM_KEYS.has(program.key) || VIM_NAME.test(program.name ?? "");
}

export default class NavRight extends View {
  init() {
    if (checking()) return;
    const overlay = props()?.overlay;
    if (overlay) closeOverlay(overlay);
    const current = focused();
    const terminal = current?.terminal
      ? terminals().find((t) => t.address === current.terminal)
      : null;
    const pane = current?.pane ? panes().find((p) => p.pane === current.pane) : null;
    const program = terminal?.program ?? pane?.program;
    if (isVimLike(program) || !current?.pane) {
      run("terminal.send_key", { keys: KEY });
    } else {
      run("pane.go", { direction: DIRECTION });
    }
  }

  render() {
    return div();
  }
}
