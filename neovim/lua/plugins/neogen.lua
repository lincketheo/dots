-- Documentation generator
require('neogen').setup({
  languages = {
    ['cpp.doxygen'] = require('neogen.configurations.cpp')
  }
})
