
require 'webfile'

class DEF
    
    SITE_ROOT            = '/home/nas/code/allmedweb'
    SITE_CONF            = SITE_ROOT + '/conf/'
    MANAGED_FILES_PATH 	 = SITE_ROOT + '/www/mngd/'
    MANAGED_FILES_URL 	 = '/mngd/'
    TEMPLATE_ROOT 	 = SITE_ROOT + '/tmpl/'
    ACCESS_DENY_TEMPLATE = TEMPLATE_ROOT + 'access_deny.html'
    HELP_EMAIL 		 = 'help@allmed.net'
    HTDOCS_ROOT          = SITE_ROOT + '/www'

    IMG_NAV_ELEMENT_T    = FileType.new( 1 ) 
    IMG_RGB_THUMBNAIL_T  = FileType.new( 2 )
    IMG_RGB_MEDIUM_T     = FileType.new( 3 )
    IMG_EMBLEM_T         = FileType.new( 4 )

    IMG_DEL              = WebFile.new( 1 )
    IMG_BLANK_THUMB      = WebFile.new( 2 )
    IMG_ADD              = WebFile.new( 3 )
    IMG_UP_ARROW         = WebFile.new( 4 )
    IMG_DOWN_ARROW       = WebFile.new( 5 )

    LOCAL_NETMASK_REGEX  = Regexp.new( /^192\.168\.0|^12\.10\.125/ )

    HTTP_OK     = 200
    HTTP_404 	= 404
    HTTP_MOVED 	= 302
    HTTP_DENIED = 403

    # type of attributes
    ATTR_MULTI_CHOICE = 1
    ATTR_NUM_PROMPT   = 2
    ATTR_TEXT_PROMPT  = 3

    # various administration roles
    ROLE_GENERAL_MODIFY  = 1
    ROLE_ITEM_MODIFY     = 2
    ROLE_SKU_MODIFY      = 3
    ROLE_CATEGORY_MODIFY = 4
    ROLE_ATTR_MODIFY     = 5
    ROLE_USER_MODIFY     = 6
    ROLE_SKU_CREATE      = 7

    OP_HIDE_IMG          = 1

end
