


require 'nas/db'
require 'nas/inv/attribute'


module NAS

module INV


module OldItemMap

    def OldItemMap.get( oldid )
	return DB.instance.singleval( "select new_id from web_items_map where old_id = #{oldid.to_i}" )
    end



end

end

end
