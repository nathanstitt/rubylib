require 'nas/inv/item_attribute'
require 'nas/inv/category'
require 'nas/dbtables/dbtables'
require 'nas/inv/attribute'
require 'nas/inv/attribute_value'
require 'nas/inv/sku'
require 'nas/inv/item_base/ItemBase'
require 'nas/dbtables/dbtables'
require 'nas/util'
require 'nas/www/default-elements'

module NAS

module INV

class ItemDrawer < DBTables::ItemDisplayHandlers


    def initialize(vars)
	super(vars)
    end

    DEFAULT = ItemDrawer.new( 1 )
    BADGES  = ItemDrawer.new( 2 )

    def ItemDrawer.get( id )
	case id.to_i
	when 1 then return DEFAULT
	when 2 then return BADGES
	else
	    return ItemDrawer.new( id )
	end
    end
end




end # module INV


end # module NAS
