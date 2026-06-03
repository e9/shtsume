(function () {
  var quit = false;
  var queue = [];
  var backoff = 1;
  var ready = false;

  Module["print"] = function (line) {
    if (typeof postMessage === "function") {
      postMessage(line);
    } else if (typeof console !== "undefined" && console.log) {
      console.log(line);
    }
  };

  function poll() {
    var command = queue.shift();
    if (quit || command === undefined) return;
    if (command === "quit") {
      quit = true;
      return;
    }
    var tryLater = Module["ccall"](
      "usi_command",
      "number",
      ["string"],
      [command]
    );
    if (tryLater) queue.unshift(command);
    backoff = tryLater ? backoff * 2 : 1;
    setTimeout(poll, backoff);
  }

  Module["postMessage"] = function (command) {
    queue.push(command);
    if (ready && queue.length === 1) poll();
  };

  Module["postRun"] = function () {
    ready = true;
    if (queue.length) poll();
  };
})();
