NAME = letmesee
VERSION = `grep '^LetMeSee_VERSION' letmesee.rb | sed -e 's/.* //' -e "s/'//g"`

FILES =  AUTHORS ChangeLog COPYING INSTALL NEWS README TODO config.rb.sample
FILES += dot.htaccess index.rhtml.ja letmesee.rb extract.rb

dist: 
	rm -rf $(NAME)-$(VERSION) $(NAME)-$(VERSION).tar.gz
	mkdir $(NAME)-$(VERSION)
	for file in $(FILES); do \
		cp $$file $(NAME)-$(VERSION)/ || exit 1; \
	done
	tar cf - $(NAME)-$(VERSION)/ | \
		gzip -9 > $(NAME)-$(VERSION).tar.gz
	rm -rf $(NAME)-$(VERSION)

copy: dist
	scp -p $(NAME)-$(VERSION).tar.gz openlab.jp:edict/letmesee/dist/
