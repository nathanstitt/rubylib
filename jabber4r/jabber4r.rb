# License: see LICENSE.txt
#  Jabber4R - Jabber Instant Messaging Library for Ruby
#  Copyright (C) 2002  Rich Kilmer <rich@infoether.com>
# 

##
# The Jabber module is the main namespace for all Jabber modules
# and classes.
#
module Jabber
  VERSION_MAJOR = 0
  VERSION_MINOR = 6
  RELEASE = 0
  DEBUG = false
end

require "nas/jabber4r/session"
require "nas/jabber4r/protocol"
require "nas/jabber4r/roster"
require "nas/jabber4r/jid"
require "nas/jabber4r/vcard"

