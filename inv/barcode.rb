require 'nas/dbtables/dbtables'
require 'nas/inv/sku'
module NAS

module INV

class Barcode < DBTables::Barcode

    def Barcode.get( barcode )
	h = Hash[ 'value' => barcode ] 
	barcodes=Barcode.matching( h )
	if barcodes.empty?
	    nil
	else
	   barcodes.first.sku
	end
     end

    def Barcode.set( sku, barcode )
	bcs = Barcode.matching( Hash['value'=>barcode] )
	if bcs.empty?
	    Barcode.new( Hash['value'=>barcode,'sku_id'=>sku.db_pk,'times_tried'=>1] )
	else
	    bc=bcs.first
	    bc.times_tried+=1
	    if bc.sku_id != sku.db_pk
		bc.destroy
	    end
	end
    end

    def initialize( var )
	super( var )
    end
    private :initialize

    def sku
	if self.times_tried >= LocalConfig::VENDOR_BARCODE_TRUST_TIMES
	    SKU.new( sku_id )
	else
	    nil
	end
    end

    def Barcode.remove( sku )
	DB.instance.exec( 'delete from barcode where sku_id = ' + sku.db_pk.to_s )
    end

    def destroy
	DB.instance.exec( 'delete from barcode where value = ' + DB.quote( value ) )
    end

end # class Barcode

end #module INV

end #module NAS
