class SortableList extends HTMLElement {
  constructor() {
    super();
    this.sortableInstance = null;
  }

  connectedCallback() {
    // Initialize Sortable when the element is added to the DOM
    this.sortableInstance = Sortable.create(this, {
      handle: '.sortable-handle',
      animation: 150,
      // Enable touch support
      touchStartThreshold: 3,
      // Dispatch custom events when items are reordered
      onEnd: (evt) => {
        const detail = {
          oldIndex: evt.oldIndex,
          newIndex: evt.newIndex,
          // Include item IDs for more reliable tracking
          itemId: evt.item.getAttribute('data-id')
        };
        
        this.dispatchEvent(new CustomEvent('item-reordered', { 
          detail,
          bubbles: true
        }));
      }
    });
  }

  disconnectedCallback() {
    // Clean up when the element is removed
    if (this.sortableInstance) {
      this.sortableInstance.destroy();
      this.sortableInstance = null;
    }
  }

  // Method to programmatically update order
  updateOrder(newOrderIds) {
    // First check if we need to do anything
    const currentIds = Array.from(this.children).map(el => el.getAttribute('data-id'));
    if (JSON.stringify(currentIds) === JSON.stringify(newOrderIds)) return;
    
    // Create a document fragment to reorder without multiple reflows
    const fragment = document.createDocumentFragment();
    const itemsMap = {};
    
    // Create a map of id -> element
    Array.from(this.children).forEach(item => {
      itemsMap[item.getAttribute('data-id')] = item;
    });
    
    // Add elements to fragment in new order
    newOrderIds.forEach(id => {
      if (itemsMap[id]) {
        fragment.appendChild(itemsMap[id]);
      }
    });
    
    // Replace all children with the reordered fragment
    this.innerHTML = '';
    this.appendChild(fragment);
  }
}

// Register the custom element
customElements.define('sortable-list', SortableList);

// A button that copies its `text` attribute to the clipboard, for example a
// leaderboard formatted for pasting into Discord. Elm renders it with no
// children (see Components.CopyButton), so the inner button created here is
// never touched by Elm's virtual DOM. The text is read at click time, so it is
// always whatever Elm last rendered.
class CopyButton extends HTMLElement {
  static get observedAttributes() {
    return ['label'];
  }

  constructor() {
    super();
    this.button = null;
    this.resetTimer = null;
  }

  connectedCallback() {
    if (this.button) return;
    this.button = document.createElement('button');
    this.button.type = 'button';
    this.button.className = 'copy-button';
    this.button.textContent = this.label();
    this.button.addEventListener('click', () => this.copy());
    this.appendChild(this.button);
  }

  disconnectedCallback() {
    clearTimeout(this.resetTimer);
  }

  attributeChangedCallback() {
    if (this.button && !this.resetTimer) {
      this.button.textContent = this.label();
    }
  }

  label() {
    return this.getAttribute('label') || 'Copy';
  }

  copy() {
    const text = this.getAttribute('text') || '';
    const writing = navigator.clipboard
      ? navigator.clipboard.writeText(text)
      : Promise.reject(new Error('Clipboard not available'));
    writing.then(
      () => this.flash('Copied!'),
      () => this.flash('Copy failed')
    );
  }

  flash(message) {
    clearTimeout(this.resetTimer);
    this.button.textContent = message;
    this.resetTimer = setTimeout(() => {
      this.resetTimer = null;
      this.button.textContent = this.label();
    }, 2000);
  }
}

customElements.define('copy-button', CopyButton);
