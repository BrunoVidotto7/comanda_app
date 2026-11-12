import { CloseIcon, SearchIcon } from "./icons";
import styles from "./search.module.css";

interface Props {
  value: string;
  onChange: (value: string) => void;
}

export function SearchBox({ value, onChange }: Props) {
  return (
    <div className={styles.searchWrap}>
      <label className={styles.search}>
        <SearchIcon />
        <input
          type="search"
          value={value}
          onChange={(event) => onChange(event.target.value)}
          placeholder="Buscar prato ou categoria"
          aria-label="Buscar prato ou categoria"
          autoComplete="off"
          enterKeyHint="search"
        />
      </label>
      {value && (
        <button type="button" className={styles.clearSearch} aria-label="Limpar busca" onClick={() => onChange("")}>
          <CloseIcon />
        </button>
      )}
    </div>
  );
}
