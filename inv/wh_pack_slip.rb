require 'nas/inv/wh_shipment_form'



module NAS

module INV

class WHPackSlip < WHShipmentForm


   def initialize( so, skus )
       @skus = skus
       super( so )
   end

   def each_sku
       @skus.each{ | s | yield s }
   end

   def top_margin
       30
   end



   def add_totals(x)
       SetX(x)
       Cell( 70, 5, '', 'T', 0, 'R' )
   end

   def add_logo
       Image( "#{LocalConfig::NAS_LIB_ROOT}misc/logo-long.png",10,5,85 )
   end

   def ending_space_needed
       55
   end

   def printer_command
       LocalConfig::PACKSLIP_PRINTER_COMMAND
   end

   def add_history
       self.SetStdFont
       if @so.shipped? && @so.picked?
	   Cell( 100, 6, sprintf("Picked: %s - %s %s",@so.picked_by, @so.picked_on.strftime("%m/%d/%Y") , @so.picked_on.strftime("%I:%M%p") ), 'T', TO_RIGHT,ALIGN_CENTER )
	   Cell( 0, 6, sprintf("Shipped: %s - %s %s",@so.shipped_by, @so.shipped_on.strftime("%m/%d/%Y") , @so.shipped_on.strftime("%I:%M%p") ), 'T', TO_NEXT, ALIGN_CENTER )
       elsif @so.shipped? 
	   Cell( 0, 6, sprintf("Shipped: %s - %s %s",@so.shipped_by, @so.shipped_on.strftime("%m/%d/%Y") , @so.shipped_on.strftime("%I:%M%p") ), 'T', TO_NEXT, ALIGN_CENTER )
       elsif @so.picked?
	   Cell( 0, 6, sprintf("Picked: %s - %s %s",@so.picked_by, @so.picked_on.strftime("%m/%d/%Y") , @so.picked_on.strftime("%I:%M%p") ), 'T', TO_BEGIN, ALIGN_CENTER )
       end
       self.SetStdFont
   end

   def finalize
       super
       place_atr_form
   end

   def place_atr_form
       
       self.SetY( 200 )
       self.SetFillColor(0,0,0)
       self.SetTextColor(255)
       self.SetFont('Times','BI',16)
       self.Cell( 110,6, 'Thank You for Your Order','LR',2,'C',1 )
       self.SetFont('Times','BI',14)
       self.SetTextColor(0)
       self.Cell( 110,6, 'Your complete satisfaction is important to us!','LR',2,'C' )
       self.SetFont('Times','BI',10)
       self.Cell( 110,4,'Please use the following guidelines if returning any items.','LR',2,'C')
       self.SetFont('Times','',8)
       str=<<EOS
* Contact Alliance Medical within 5 days after you receive your order
   for an Authorization To Return (ATR) number.
* Write the ATR# on the shipping label provided and place on the outside of box.
* Returned items must be in new, resalable condition with original packaging.
* If items are not returned within 30 days, a 25% restocking fee will be charged.
* Some items are non-returnable unless it is an Alliance error or damaged in shipment.
   Included are special order or customized items, sterile products, IV fluids, vials, amps,
   preload drugs, and clothing which has been worn, laundered, or hemmed to 30 inches or less.
EOS
       str.chomp!
       self.MultiCell( 110,4, str,'BLR',2,'L' )
       self.SetFont('Times','BI',10)
       xpos=120
       ypos=self.GetY
       self.SetXY( xpos, ypos )
       self.Rotate( 90 )
       
       self.SetFont( 'helvetica', '',6 )
       self.Cell( 48,3,'Cut here and use as return label','TLR',2,'C' )
       self.Cell( 48,2,'Must include ATR# or package will be refused','BLR',2,'C')
       
       self.Rotate(0)

       self.SetLineWidth( 0.4 )
       self.SetDash( 1,1 )
       xpos+=7
       top=self.GetY-55

       self.Line( xpos, ypos+2, xpos, top )
       self.Line( xpos, top, 220, top )
       self.Line( xpos, ypos+2, 220, ypos+2 )
       xpos+=2
       self.SetDash
       self.SetLineWidth( 0.2 )
       self.SetTextColor(255)
       self.SetLargeFont
       ypos-=48
       self.SetXY( xpos, ypos )
       self.Cell( 35,6,'ATR # ',1,0,'C',1 )
       self.Cell( 0,6,'',1,2,'C' )
       self.SetX( xpos )
       self.SetTextColor(0)
       self.Cell( 35,5,'','LB',0 )
       self.Cell( 0,5,'','R', 1 )
       self.SetX( xpos )
       self.Cell( 35,5,'','LB',0 )
       self.Cell( 0,5,'','R', 1 )
       self.SetX( xpos )
       self.Cell( 35,5,'','LB',0 )
       self.Cell( 0,5,'','R', 1 )
       self.SetX( xpos )
       self.SetXLargeFont
       self.Cell( 0,3,'','LR',1,'C' )
       self.SetX( xpos )
       self.Cell( 20,6,'','L',0 )
       self.Cell( 0,6,'Alliance Medical','R',1,'C' )
       self.SetX( xpos )
       self.Cell( 20,6,'','L',0 )
       self.Cell( 0,6,'Attn: Receiving','R',1,'C' )
       self.SetX( xpos )
       self.Cell( 20,6,'','L',0 )
       self.Cell( 0,6,'8624 Rt. C','R',1,'C' )
       self.SetX( xpos )
       self.Cell( 20,6,'','LB',0 )
       self.Cell( 0,6,'Lohman, MO 65053','BR',1,'C' )
       self.SetX( xpos )
   end


   def add_footer
       SetXY( 0, 258 )
       self.Image( "#{LocalConfig::NAS_LIB_ROOT}misc/logo-long.png",80,250,50 )
       self.SetXLargeFont
       Cell( 0, 5, "Pg #{self.PageNo}/{nb}", NO_BORDER, TO_BEGIN, ALIGN_RIGHT )
       self.SetLargeFont
       Cell(  0, 5, "www.AllMed.net / 888-633-6908 phone / 800-4ALLMED fax / customercare@allmed.net", 0, TO_BELOW, ALIGN_CENTER )
       self.SetStdFont
       add_type
   end

   def add_partial_warning( so )
       if so.partial
	   SetXY( 100, 5 )
	   self.SetXLargeFont
 	   Cell(100,6,'THIS ORDER HAS PARTIAL SHIPMENT',0,1,'L',0 )
	   self.SetStdFont
       end
   end

   
   def add_type( first_line=nil, second_line=nil )
       return if ! first_line && ! second_line
       self.SetXLargeFont
       x=self.GetX
       y=self.GetY
       SetXY( 105, 15 )
       Cell(100,6,first_line,0,TO_BELOW,'C',0 )
       self.SetLargeFont
       Cell(100,6,second_line,0,1,'C',0 )
       SetXY( x,y )
       self.SetStdFont
   end
end



class WHCompletePackSlip < WHPackSlip
    SKUWIDTHS=[15,10,10,50,110 ]

    def add_type
	super( 'COMPLETE order packing slip', '( lists all the items shipped in this shipment )' )
    end

   def add_sku_header
       super
       return if @suppress_headings
       self.SetLargeFont
       Cell( SKUWIDTHS[0], 5, 'Req', 'B', 0 )
       Cell( SKUWIDTHS[1], 5, 'Ship', 'B', 0 )
       Cell( SKUWIDTHS[2], 5, 'Back', 'B', 0 )
       Cell( SKUWIDTHS[3], 5, 'Item', 'B', 0,'C' )
       Cell( SKUWIDTHS[4], 5, 'Description', 'B', 1 )
       self.SetStdFont
   end


   def add_sku( sku )
       self.SetFixedFont
       Cell( SKUWIDTHS[0], 5, sku.req.to_s, 0, 0, 'C' )
       Cell( SKUWIDTHS[1], 4, sku.qty_shipped.to_s, 0, 0, 'L' )
       Cell( SKUWIDTHS[2], 4, sku.back_ordered.to_s, 0, 0, 'C' )
       Cell( SKUWIDTHS[3], 5, sku.code, 0, 0, 'C' )
       Cell( SKUWIDTHS[4], 5, sku.descrip, 0, 1, 'L' )
   end
end


class WHPackagePackSlip < WHPackSlip
    SKUWIDTHS=[ 15,3,15,50,110 ]

    def add_type
	super( 'PACKAGE ONLY packing slip','( lists ONLY items in the attached mixed-contents package )' )
    end

   def add_sku_header
       super
       return if @suppress_headings
       self.SetLargeFont
       Cell( SKUWIDTHS[0], 5, 'Req Qty', 'B', 0, 'C' )
       Cell( SKUWIDTHS[1], 5, '',    'B', 0)
       Cell( SKUWIDTHS[2], 5, 'Pkg Qty', 'B', 0, 'C' )
       Cell( SKUWIDTHS[3], 5, 'Item', 'B', 0,'C' )
       Cell( SKUWIDTHS[4], 5, 'Description', 'B', 1 )
       self.SetStdFont
   end


   def add_sku( sku )
       return if sku.qty_shipped == 0
       self.SetFixedFont
       Cell( SKUWIDTHS[0], 5, sku.req.to_s, 0, 0, 'C' )
       Cell( SKUWIDTHS[1], 5, '',    '', 0 )
       Cell( SKUWIDTHS[2], 5, sku.qty_shipped.to_s, 0, 0, 'C' )
       Cell( SKUWIDTHS[3], 5, sku.code, 0, 0, 'C' )
       Cell( SKUWIDTHS[4], 5, sku.descrip, 0, 1, 'L' )
   end

end


class WHHandPrintPackSlip < WHPackSlip
    SKUWIDTHS=[ 15,3,15,3,15,50,110 ]

    def initialize( so )
	super( so, so.skus )
    end
    

    def add_type
	super( 'COMPLETE order packing slip', '( lists all the items shipped in this shipment )' )
    end

   def add_sku_header
       super
       return if @suppress_headings
       self.SetLargeFont
       Cell( SKUWIDTHS[0], 5, 'Req', 'B', 0,'C' )
       Cell( SKUWIDTHS[1], 5, '',    '', 0)
       Cell( SKUWIDTHS[2], 5, 'Ship', 'B', 0,'C' )
       Cell( SKUWIDTHS[3], 5, '',    '', 0)
       Cell( SKUWIDTHS[4], 5, 'Back', 'B', 0,'C' )
       Cell( SKUWIDTHS[5], 5, 'Item', 'B', 0,'C' )
       Cell( SKUWIDTHS[6], 5, 'Description', 'B', 1 )
       self.SetStdFont
       self.SetY( self.GetY+3 )
   end


   def add_sku( sku )
       self.SetFixedFont
       Cell( SKUWIDTHS[0], 5, sku.req.to_s, 0, 0, 'C' )
       Cell( SKUWIDTHS[1], 8, '', 0, 0, 'C' )
       Cell( SKUWIDTHS[2], 5, '', 'B', 0, 'C' )
       Cell( SKUWIDTHS[3], 8, '', 0, 0, 'C' )
       Cell( SKUWIDTHS[4], 5, '', 'B', 0, 'C' )
       Cell( SKUWIDTHS[5], 8, sku.code, 0, 0, 'C' )
       Cell( SKUWIDTHS[6], 8, sku.descrip, 0, 1, 'L' )
   end

end






end


end
