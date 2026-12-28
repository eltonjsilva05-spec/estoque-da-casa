// Grava o ícone e as informações de versão no .exe do app (sem Wine/rcedit).
// Uso: node set-exe-icon.js <caminho-do-exe> <caminho-do-ico>
const fs = require("fs");
const ResEdit = require("resedit");

const [exePath, icoPath] = process.argv.slice(2);
const pkg = require("./package.json");
const [vMaj, vMin, vPatch] = pkg.version.split(".").map(Number);
if (!exePath || !icoPath) {
  console.error("uso: node set-exe-icon.js <exe> <ico>");
  process.exit(1);
}

const exe = ResEdit.NtExecutable.from(fs.readFileSync(exePath), { ignoreCert: true });
const res = ResEdit.NtExecutableResource.from(exe);

const iconFile = ResEdit.Data.IconFile.from(fs.readFileSync(icoPath));
const groups = ResEdit.Resource.IconGroupEntry.fromEntries(res.entries);
const groupId = groups.length ? groups[0].id : 1;
ResEdit.Resource.IconGroupEntry.replaceIconsForResource(
  res.entries, groupId, 1033, iconFile.icons.map((item) => item.data)
);

const vi = ResEdit.Resource.VersionInfo.fromEntries(res.entries)[0];
if (vi) {
  vi.setFileVersion(vMaj, vMin, vPatch, 0, 1033);
  vi.setProductVersion(vMaj, vMin, vPatch, 0, 1033);
  vi.setStringValues({ lang: 1033, codepage: 1200 }, {
    CompanyName: "Estoque da Casa",
    FileDescription: "Estoque da Casa",
    FileVersion: pkg.version,
    InternalName: "Estoque da Casa",
    LegalCopyright: "Estoque da Casa",
    OriginalFilename: "Estoque da Casa.exe",
    ProductName: "Estoque da Casa",
    ProductVersion: pkg.version,
  });
  vi.outputToResourceEntries(res.entries);
}

res.outputResource(exe);
fs.writeFileSync(exePath, Buffer.from(exe.generate()));
console.log("ícone e versão gravados em", exePath);
