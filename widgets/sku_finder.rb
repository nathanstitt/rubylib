require 'nas/inv/sku.rb'

module NAS

module Widgets

class SkuFinder < Gtk::VBox
    
    attr_accessor :master

    def initialize( master )
	@master=master
	super
	@entry = Gtk::Entry.new
	@entry.signal_connect('key_press_event'){ |widget,key| got_key( widget,key ) }
	@entry.signal_connect('activate'){ |widget| got_activate( widget ) }
	self.pack_start( @entry,false,true,0 )
	
	@grid=Gtk::TreeView.new
	@grid.signal_connect('cursor_changed'){ |widget| @entry.text = @grid.model.get_value( @grid.selection.selected, 0 ) }
	@grid.signal_connect('row_activated'){ |widget, path, treeview | got_activate( @entry ) }

	win=Gtk::ScrolledWindow.new
	win.hscrollbar_policy=Gtk::POLICY_NEVER
	win.vscrollbar_policy=Gtk::POLICY_AUTOMATIC
	win.add(@grid )

	self.pack_start( win,true,true,0)
	self.set_homogeneous(false)
	column = Gtk::TreeViewColumn.new("Item",Gtk::CellRendererText.new, {:text => 0 })

	column.min_width = 150

	@grid.append_column(column)

	column = Gtk::TreeViewColumn.new("Description", Gtk::CellRendererText.new,{:text => 1} )

	column.min_width = 300

	@grid.append_column(column)

	@grid_items = Gtk::ListStore.new(String, String)

	@grid.model = @grid_items
    end


    def got_activate( widget )
	sku=current_sku
	if ! sku
	    dialog = Gtk::MessageDialog.new( nil,Gtk::Dialog::MODAL,Gtk::MessageDialog::ERROR,Gtk::MessageDialog::BUTTONS_CLOSE,"#{widget.text} not found!" )
	    dialog.run
	    dialog.destroy
	else
	    @master.got_sku( sku )
	    clear
	end
    end

    def clear
	@grid_items.clear
	@entry.text = ""
	self.focus
    end

    def focus
	@entry.grab_focus
    end

    def current_value
	@entry.text.upcase
    end

    def current_sku
	skus=NAS::INV::SKU.find( current_value, false )
	if ! skus.empty?
	    skus.first
	else
	    nil
	end
    end

    def nearest_match
	iter = @grid.model.iter_first
	if iter
	    iter[0].upcase
	else
	    nil
	end
    end

    def got_key( widget, key )
	char = Gdk::Keyval.to_name( key.keyval )
	char.delete!( 'KP_' )
	if 1 == char.size
	    char = char[0]
	    if char > 47 && char < 123
		@grid_items.clear
		sql = 'select code, descrip from sku where code like \'' + (widget.text + sprintf('%c',char)).upcase + '%\' limit 100'
		res = DB.instance.exec( sql )
		res.result.each do |tupl|
		    line = @grid_items.append
		    line[0] = tupl[0]
		    line[1] = tupl[1]
		end
	    end
	else if 'BackSpace' == char
		 @grid_items.clear
		 if widget.text.size > 1
		     sql = 'select code, descrip from sku where code like \'' + widget.text.chop + '%\' limit 100'
		     res = DB.instance.exec( sql )
		     res.result.each do |tupl|
			line = @grid_items.append
			line[0] = tupl[0]
			line[1] = tupl[1]
		    end
		 end
	     end
	end
	false
    end
end


end # module Widget

end # module NAS
