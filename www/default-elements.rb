require 'nas/www/template'
require 'nas/file_type'

module NAS

module WWW


    IMG_NAV_ELEMENT_T    = WebFile::Type.new( 1 ) 
    IMG_RGB_THUMBNAIL_T  = WebFile::Type.new( 2 )
    IMG_RGB_MEDIUM_T     = WebFile::Type.new( 3 )
    IMG_EMBLEM_T         = WebFile::Type.new( 4 )

    IMG_DEL              = WebFile.new( 1 )
    IMG_BLANK_THUMB      = WebFile.new( 2 )
    IMG_ADD              = WebFile.new( 3 )
    IMG_UP_ARROW         = WebFile.new( 4 )
    IMG_DOWN_ARROW       = WebFile.new( 5 )
    IMG_WAVING_MONEY     = WebFile.new( 6 )
    IMG_STAR_LG          = WebFile.new( 7 )
    IMG_STAR_SM          = WebFile.new( 8 )

    IMG_UP_FNCY_ARROW    = IMG_UP_ARROW #WebFile.new( 9 )
    IMG_DOWN_FNCY_ARROW  = IMG_DOWN_ARROW #WebFile.new( 10 )

    HTML_HEADER = WWW::Template.new( 'default-header.html' )
    HTML_FOOTER = WWW::Template.new( 'default-footer.html' )

end # module WWW

end # module NAS

