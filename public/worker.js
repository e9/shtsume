importScripts("./shtsume.js");

const modPromise = Shtsume();

onmessage = async (e) => {
  const mod = await modPromise;
  mod.postMessage(String(e.data));
};
