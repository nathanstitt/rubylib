require 'nas/dbtables/dbtables'
require 'nas/inv/sku'
module NAS

module INV

class SKU

class Weight < DBTables::SkuWeight

    def Weight.create( sku, weight )
    	h= Hash['weight'=>weight,'sku_id'=>sku.db_pk ]
	ws=Weight.matching( h )
	if ws.empty?
	   h['times_tried']=1
	   Weight.new( h )
	else
	    w=ws.first
	    w.times_tried+=1
	    w
	end 
    end

    def initialize( var )
	super( var )
    end
    private :initialize

    def weight
	if self.times_tried >= LocalConfig::SKU_WEIGHT_TRUST_TIMES
	    self.weight
	else
	    nil
	end
    end

    def Weight.remove( sku )
	DB.instance.exec( 'delete from sku_weight where sku_id = ' + sku.db_pk )
    end

    def Weight.get( sku )
	h = Hash[ 'sku_id' => sku.db_pk ]
	bc=nil
	Weight.matching( h ).each{ | b | bc=b }
	if bc
	    bc.weight
	else
	   nil
	end
     end


    def destroy
	DB.instance.exec( 'delete from sku_weight where sku_id = ' + DB.quote( pk ) )
    end

end #class Weight

end #class SKU

end #module INV


end #module NAS
