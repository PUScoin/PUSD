const HUSD = artifacts.require("HUSD");

module.exports = function (deployer) {
  deployer.deploy(HUSD);
};
