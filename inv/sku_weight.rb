require 'nas/dbtables/dbtables'
require 'nas/inv/sku'
module NAS

module INV

class SKU

class Weight < DBTables::SkuWeight

      BAD_CODES = ['MISC']

    def initialize( var )
	super( var )
    end
    private :initialize


    def valid_weight
	if self.times_tried >= LocalConfig::SKU_WEIGHT_TRUST_TIMES
	    self.weight
	else
	    nil
	end
    end

    def Weight.remove( sku )
	DB.instance.exec( 'delete from sku_weight where sku_id = ' + sku.db_pk.to_s )
    end

    def Weight.get( sku )
	return nil if ! sku
	h = Hash[ 'sku_id' => sku.db_pk ]
	bc=Weight.find_one_matching( h )
	if bc
	    bc.valid_weight
	else
	   nil
	end
     end


    def Weight.set( sku, weight )
	return nil if ( ( ! sku ) || ( ! weight ) || ( weight <= 0.01 ) )
	return nil if BAD_CODES.include?( sku.code.upcase )
	h= Hash['sku_id'=>sku.db_pk ]
	obj=Weight.find_one_matching( h )
	if obj
	    obj.times_tried+=1
	    if ( weight >= obj.weight+0.5 ) || ( weight <= ojb.weight-0.5 )
		obj.destroy
		return nil
	    end
	    return obj
	else
	   h['times_tried']=1
	   h['weight']=weight
	    return Weight.new( h )
	end
    end


    def destroy
	DB.instance.exec( 'delete from sku_weight where sku_id = ' + DB.quote( pk ) )
    end

end #class Weight

end #class SKU

end #module INV


end #module NAS
