

class DEF

    MANAGED_FILES_PATH 	 = '/home/nas/code/allmedweb/www/mngd/'
    MANAGED_FILES_URL 	 = '/mngd/'
    TEMPLATE_ROOT 	 = '/home/nas/code/allmedweb/tmpl/'
    ACCESS_DENY_TEMPLATE = '/home/nas/code/allmedweb/tmpl/access_deny.html'
    ITEM_IMG_PATH 	 = '/home/nas/code/allmedweb/www/img/mngd/items/'
    HELP_EMAIL 		 = 'help@allmed.net'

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
end
