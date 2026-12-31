// ===== MOBILE NAV TOGGLE =====
const menuBtn = document.querySelector('.nav-menu-btn');
const navLinks = document.querySelector('.nav-links');
if (menuBtn && navLinks) {
  menuBtn.addEventListener('click', () => {
    navLinks.classList.toggle('open');
  });
}

// ===== ANNOUNCEMENT BANNER CLOSE =====
const bannerClose = document.querySelector('.banner-close');
if (bannerClose) {
  bannerClose.addEventListener('click', () => {
    document.querySelector('.banner').style.display = 'none';
  });
}

// ===== GALLERY LIGHTBOX =====
const lightbox = document.getElementById('lightbox');
const lightboxImg = document.getElementById('lightbox-img');
const lightboxClose = document.getElementById('lightbox-close');
const lightboxPrev = document.getElementById('lightbox-prev');
const lightboxNext = document.getElementById('lightbox-next');
const galleryImgs = document.querySelectorAll('.gallery-feature, .season-grid img');

if (lightbox) {
  let currentIndex = 0;

  function showPhoto(index) {
    currentIndex = (index + galleryImgs.length) % galleryImgs.length;
    const img = galleryImgs[currentIndex];
    lightboxImg.src = img.src;
    lightboxImg.alt = img.alt;
  }

  galleryImgs.forEach((img, index) => {
    img.addEventListener('click', () => {
      showPhoto(index);
      lightbox.classList.add('active');
    });
  });

  lightboxClose.addEventListener('click', () => lightbox.classList.remove('active'));
  lightboxPrev.addEventListener('click', (e) => { e.stopPropagation(); showPhoto(currentIndex - 1); });
  lightboxNext.addEventListener('click', (e) => { e.stopPropagation(); showPhoto(currentIndex + 1); });

  lightbox.addEventListener('click', (e) => {
    if (e.target === lightbox) lightbox.classList.remove('active');
  });

  document.addEventListener('keydown', (e) => {
    if (!lightbox.classList.contains('active')) return;
    if (e.key === 'Escape') lightbox.classList.remove('active');
    if (e.key === 'ArrowLeft') showPhoto(currentIndex - 1);
    if (e.key === 'ArrowRight') showPhoto(currentIndex + 1);
  });
}
