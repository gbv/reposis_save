function replaceMaskedEmails() {
  document.querySelectorAll("span.madress").forEach(span => {
    const address = span.textContent.replace(" [at] ", "@");
    const link = document.createElement("a");
    link.href = `mailto:${address}`;
    link.textContent = address;
    span.replaceWith(link);
  });
}

function ignoreEmptyFieldsOnSubmit(event) {
  const form = event.currentTarget;
  const inputs = form.querySelectorAll('input');
  inputs.forEach(input => {
    if (!input.value) {
      input.dataset.nameBackup = input.name;
      input.removeAttribute('name');
    }
  });
  // Restore field names after the form is submitted
  // setTimeout ensures this runs after the submit event completes
  setTimeout(() => {
    inputs.forEach(input => {
      if (input.dataset.nameBackup) {
        input.name = input.dataset.nameBackup;
        delete input.dataset.nameBackup;
      }
    });
  }, 0);
}

function removeGenreOptions(values) {
  const select = document.querySelector("select#genre");
  if (!select) {
    return;
  }
  Array.from(select.options).forEach(option => {
    if (values.includes(option.value)) {
      option.remove();
    }
  });
}

function setupGenreObserver(values) {
  const observer = new MutationObserver(() => {
    removeGenreOptions(values);
  });
  observer.observe(document.body, {childList: true, subtree: true});
  return observer;
}

function setupImagePager() {
  const gallery = document.querySelector(".save-image-gallery");
  const pager = gallery?.querySelector(".save-image-pager");
  if (!pager) {
    return;
  }
  const images = JSON.parse(gallery.dataset.images);
  const link = gallery.querySelector(".save-image-viewer");
  const download = gallery.querySelector(".save-image-download");
  const image = gallery.querySelector("img");
  const count = pager.querySelector(".save-image-count");
  let index = 0;
  const show = next => {
    index = (next + images.length) % images.length;
    image.src = images[index].src;
    link.href = images[index].href;
    download.href = images[index].download;
    count.textContent = `${index + 1} / ${images.length}`;
  };
  pager.querySelector(".save-image-previous").addEventListener("click", () => show(index - 1));
  pager.querySelector(".save-image-next").addEventListener("click", () => show(index + 1));
}

function initSearchToggler() {
  document.querySelectorAll('.js-search-toggler').forEach(toggler => {
    toggler.addEventListener('click', () => {
      const isOpen = document.querySelector('.search-bar').classList.toggle('open');
      document.querySelector('.search-toggler').classList.toggle('opened', isOpen);
      if (isOpen) {
        document.querySelector('#searchbar').focus();
      }
    });
  });
}

function replaceBrokenInstitutionObjectThumbnails() {
  document.querySelectorAll(".save-institution-objects__thumbnail img[data-placeholder]").forEach(img => {
    const showPlaceholder = () => {
      img.src = img.dataset.placeholder;
      img.removeAttribute("data-placeholder");
    };
    if (img.complete && img.naturalWidth === 0) {
      showPlaceholder();
      return;
    }
    img.addEventListener("error", showPlaceholder, { once: true });
  });
}

function init() {
  const genresToRemove = ["series", "journal"];
  setupGenreObserver(genresToRemove);
  document.querySelector('form.searchfield_box')?.addEventListener('submit', ignoreEmptyFieldsOnSubmit);
  replaceMaskedEmails();
  setupImagePager();
  removeGenreOptions(genresToRemove);
  initSearchToggler();
  replaceBrokenInstitutionObjectThumbnails();
}

document.addEventListener("DOMContentLoaded", init);
