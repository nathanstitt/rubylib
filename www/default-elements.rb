require 'nas/www/templates'
require 'nas/webfile'

module NAS

module WWW

class DEF




    HTML_HEADER = WWW::Template.new( 'default-header.html' )
    HTML_FOOTER = WWW::Template.new( 'default-footer.html' )


    IMG_NAV_ELEMENT_T    = FileType.new( 1 ) 
    IMG_RGB_THUMBNAIL_T  = FileType.new( 2 )
    IMG_RGB_MEDIUM_T     = FileType.new( 3 )
    IMG_EMBLEM_T         = FileType.new( 4 )

    IMG_DEL              = WebFile.new( 1 )
    IMG_BLANK_THUMB      = WebFile.new( 2 )
    IMG_ADD              = WebFile.new( 3 )
    IMG_UP_ARROW         = WebFile.new( 4 )
    IMG_DOWN_ARROW       = WebFile.new( 5 )

end


end # module WWW

end # module NAS

