const pelicanImages = Array.from({ length: 5 }, (_, index) => `pelicans${index + 1}.jpg`);

let images = "";
pelicanImages.map((pelicanImage, index) => (
    images += `
  <div>
  <img
    key="${index}"
    src="/images/pelicans/${pelicanImage}"
    alt="Pelican${index + 1}"/>
    </div>`
));
let divImages = document.querySelector("#images");
if (divImages) {
    divImages.innerHTML = images;
}
