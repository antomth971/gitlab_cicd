import './App.css';

function App() {
  const pelicanImages = Array.from({ length: 5 }, (_, index) => `pelican${index + 1}.jpg`);
  return (
    <div className="App">
      <header className="App-header">
        <div>
          <h2>Pelican Gallery</h2>
          <div className="gallery">
            {pelicanImages.map((pelicanImage, index) => (
              <img
                key={index}
                src={`/images/pelicans/${pelicanImage}`}
                alt={`Pelican ${index + 1}`}
              />
            ))}
          </div>
        </div>
      </header>
    </div>
  );
}

export default App;
